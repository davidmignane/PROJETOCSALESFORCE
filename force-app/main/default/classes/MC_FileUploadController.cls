/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 11-20-2025
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   11-07-2025   david.diop.ext@suez.com   Initial Version
 * 1.1   11-10-2025   David mignane DIOP        Correction getTokenMC
**/
public with sharing class MC_FileUploadController {
    private static final SYNC_MDT001_ParametrageSynchro__mdt metaEndpoint = SYNC_MDT001_ParametrageSynchro__mdt.getInstance('MC_Endpoint');
    private static final SYNC_MDT001_ParametrageSynchro__mdt metaClient_id = SYNC_MDT001_ParametrageSynchro__mdt.getInstance('MC_ClientId');
    private static final SYNC_MDT001_ParametrageSynchro__mdt metaClient_secret = SYNC_MDT001_ParametrageSynchro__mdt.getInstance('MC_ClientSecret');
    private static final SYNC_MDT001_ParametrageSynchro__mdt metaCategoryId = SYNC_MDT001_ParametrageSynchro__mdt.getInstance('MC_CategoryId');
    public class TokenResponse {
        public String access_token;
        public String token_type;
        public Integer expires_in;
        public String scope;
    }

    @AuraEnabled
    public static Map<String,Object> getTokenMC(string RecordId){
        try {
            Map<String,Object> response = new Map<String,Object>();
            Map<String,Object> objectRecord = getObjectRecord(RecordId,'Case');
            
            response.put('record',objectRecord.get('record'));
            response.put('contentVersions', objectRecord.get('contentVersions'));
            
            String endpoint =  metaEndpoint.Valeur__c+'v2/token';
        
            // Préparer le corps JSON
            Map<String, Object> bodyMap = new Map<String, Object>();
            bodyMap.put('grant_type', 'client_credentials');
            bodyMap.put('client_id', metaClient_id.Valeur__c);
            bodyMap.put('client_secret', metaClient_secret.Valeur__c);
        
            String requestBody = JSON.serialize(bodyMap);
            
            // Préparer la requête HTTP
            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setBody(requestBody);
            
            // Exécuter la requête
            Http http = new Http();
            HTTPResponse res;
            res = http.send(req);
            
            // Vérifier le statut HTTP
            if (res.getStatusCode() == 200 ) {
                // Désérialiser la réponse JSON
                TokenResponse tr = (TokenResponse) JSON.deserialize(res.getBody(), TokenResponse.class);
                // Retourner le token d'accès
                response.put('token',tr.access_token);
                //return tr.access_token;
            } else {
                // Gérer les erreurs HTTP
                throw new AuraHandledException('Erreur lors de la récupération du token MC. Statut: ' + res.getStatusCode() + ', Message: ' + res.getBody());
            }
            return response;
        } catch (Exception e) {
            throw new AuraHandledException('Erreur lors de la récupération du token MC: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static Map<String,Object> getObjectRecord(String RecordId,String ObjectApiName){
        // Note: objectApiName est ignoré. L'objet est déduit via le préfixe de l'Id:
        // 001 = Account, 003 = Contact, 500 = Case
        Map<String,Object> response = new Map<String,Object>();
        try {
            if (String.isBlank(RecordId) || String.isBlank(RecordId.substring(0,3))) {
                throw new AuraHandledException('RecordId invalide.');
            }
            String keyPrefix = RecordId.substring(0,3);
            String objectApi = null;
            if (keyPrefix == '003') 
            {
                objectApi = 'Contact';
            }
            else if (keyPrefix == '500') 
            {
                objectApi = 'Case';
            }
            else {
                
            }
            if (objectApi == null) {
                throw new AuraHandledException('Objet non supporté pour le RecordId fourni (préfixe: ' + keyPrefix + ').');
            }

            // Préparer la liste des champs dynamiquement (on garde exactement ces 15 champs si existants)
            List<String> wanted = new List<String>{
                'MD_EnclosedFile_Id1__c','MD_EnclosedFile_Id2__c','MD_EnclosedFile_Id3__c','MD_EnclosedFile_Id4__c','MD_EnclosedFile_Id5__c',
                'MD_EnclosedFile_Name1__c','MD_EnclosedFile_Name2__c','MD_EnclosedFile_Name3__c','MD_EnclosedFile_Name4__c','MD_EnclosedFile_Name5__c',
                'MD_EnclosedFile_Url1__c','MD_EnclosedFile_Url2__c','MD_EnclosedFile_Url3__c','MD_EnclosedFile_Url4__c','MD_EnclosedFile_Url5__c'
            };
            Schema.SObjectType sType = Schema.getGlobalDescribe().get(objectApi);
            if (sType == null) {
                throw new AuraHandledException('Impossible de décrire l\'objet: ' + objectApi);
            }
            Map<String, Schema.SObjectField> fieldsMap = sType.getDescribe().fields.getMap();

            // Construire la liste finale des champs disponibles
            List<String> selectFields = new List<String>();
            selectFields.add('Id');
            for (String f : wanted) {
                if (fieldsMap.containsKey(f)) {
                    selectFields.add(f);
                }
            }

            // Construire et exécuter le SOQL dynamique
            String soql = 'SELECT ' + String.join(selectFields, ',') +
                          ' FROM ' + objectApi +
                          ' WHERE Id = :recordId LIMIT 1';
            SObject record = Database.query(soql);

            response.put('record', record);

            // Récupérer les ContentVersion liés via ContentDocumentLink (transverse à tous les objets)
            List<ContentDocumentLink> links = [
                SELECT ContentDocumentId 
                FROM ContentDocumentLink 
                WHERE LinkedEntityId = :RecordId
            ];
            Set<Id> documentIds = new Set<Id>();
            for (ContentDocumentLink l : links) {
                documentIds.add(l.ContentDocumentId);
            }

            List<ContentVersion> contentVersions = new List<ContentVersion>();
            if (!documentIds.isEmpty()) {
                contentVersions = [
                    SELECT Id, ContentDocumentId, Title, MD_EnclosedFile_Id__c,FileExtension
                    FROM ContentVersion
                    WHERE ContentDocumentId IN :documentIds
                    AND MD_EnclosedFile_Id__c != null
                    ORDER BY CreatedDate DESC
                ];
            }
            response.put('contentVersions', contentVersions);
            return response;
        } catch (Exception e) {
            throw new AuraHandledException('Erreur getObjectRecord: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static string uploadFileToMC(String fileName,String extension,String base64Data,String token){
        try {
            Transcodification__c assetType = [select Type__c, input1__c, output1__c,output2__c from Transcodification__c where Type__c = 'MCContentBuilderAssetTypes' and input1__c =: extension LIMIT 1];
            if(assetType.Id != null && assetType.output2__c != 'NON'){
                String updatedUrl = metaEndpoint.Valeur__c.replace('auth', 'rest');
                String endpoint = updatedUrl+'asset/v1/content/assets';
                Map<String, Object> bodyMap = new Map<String, Object>();
                bodyMap.put('name',fileName);
                Map<String, Object> assetTypeMap = new Map<String, Object>();
                assetTypeMap.put('id', assetType.output1__c);
                bodyMap.put('assetType', assetTypeMap);
                Map<String, Object> categoryMap = new Map<String, Object>();
                categoryMap.put('id', metaCategoryId.Valeur__c );
                bodyMap.put('category', categoryMap);
                bodyMap.put('file',EncodingUtil.base64Decode(base64Data));
                bodyMap.put('isPublished', true);
                String requestBody = JSON.serialize(bodyMap);
                
                // Préparer la requête HTTP
                HttpRequest req = new HttpRequest();
                req.setEndpoint(endpoint);
                req.setMethod('POST');
                req.setHeader('Content-Type', 'application/json');
                req.setHeader('Authorization','Bearer '+token);
                req.setBody(requestBody);
                
                // Exécuter la requête
                Http http = new Http();
                HTTPResponse res = http.send(req);
                if (res.getStatusCode() == 200  || res.getStatusCode() == 201) {
                    // Extraire les informations demandées : ID, URL et nom
                    Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                    Integer id = (Integer) responseMap.get('id');
                    String name = (String) responseMap.get('name');
                    String publishedURL = (String) ((Map<String, Object>) responseMap.get('fileProperties')).get('publishedURL');
                    
                    // Retourner les informations sous forme JSON
                    Map<String, Object> result = new Map<String, Object>();
                    result.put('id', id);
                    result.put('name', name);
                    result.put('publishedURL', publishedURL);
                    return JSON.serialize(result);
                } else if(res.getStatusCode() == 400) {
                    Map<String, Object> responseMapError = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                    if (responseMapError.containsKey('validationErrors')) {     
                        Object ve = responseMapError.get('validationErrors');
                        if(ve instanceof List<Object>){
                            List<Object> veList = (List<Object>) ve;
                            Map<String, Object> veMap = (Map<String, Object>) veList[0];
                            if (veMap.containsKey('errorcode') && veMap.containsKey('message')) {
                                string messageError  = String.valueOf(veMap.get('message'));
                                if(messageError.containsIgnoreCase('asset type must be unique')){
                                    Integer startIndex =  messageError.indexOf('Suggested name:');
                                    if(startIndex != -1){
                                        String suggestedName = messageError.substring(startIndex +'Suggested name:'.length()).trim();
                                        // Call the method recursively with the suggested name
                                        return uploadFileToMC(suggestedName, extension, base64Data, token);
                                    }
                                }
                            }
                        }        
                    }
                }
            } else {
                return 'KO';
            }
            return '';
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    @AuraEnabled
    public static Map<String,Object>  uploadFile(String base64Data,String fileName, string extension,String RecordId,string token,Integer n){
        Map<String,Object> response = new Map<String,Object>();
        try {
            // call marketing cloud API et récupérer les variables de retour
            String mcResponseJson = uploadFileToMC(fileName, extension, base64Data, token);
            Map<String, Object> mcResp;
            system.debug(mcResponseJson);
            if (String.isBlank(mcResponseJson)) {
                mcResp = new Map<String, Object>();
            } else if( mcResponseJson == 'KO'){
                response.put('statut','KO');
            }
            else  {
                mcResp = (Map<String, Object>) JSON.deserializeUntyped(mcResponseJson);
            
                Integer mcId = (mcResp != null && mcResp.containsKey('id')) ? (Integer) mcResp.get('id') : null;
                String mcName = (mcResp != null && mcResp.containsKey('name')) ? (String) mcResp.get('name') : null;
                String mcPublishedURL = (mcResp != null && mcResp.containsKey('publishedURL')) ? (String) mcResp.get('publishedURL') : null;

                // Création du fichier dans Salesforce
            ContentVersion cv = new ContentVersion();
                cv.ContentLocation = 'S';
                cv.PathOnClient = mcName+'.'+extension;
                cv.VersionData = EncodingUtil.base64Decode(base64Data);
                cv.Title = mcName;
                cv.MD_EnclosedFile_Id__c = (mcId != null) ? String.valueOf(mcId) : null;
            insert cv;

            Id conDoc = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cv.Id].ContentDocumentId;

            // Association au record
            ContentDocumentLink cDe = new ContentDocumentLink();
                cDe.ContentDocumentId = conDoc;
                cDe.LinkedEntityId = RecordId; 
                cDe.ShareType = 'I'; 
            insert cDe;
            Integer ligneN = n+1;
            Case caseRecord = new Case();
            caseRecord.Id = RecordId;
            caseRecord.put('MD_EnclosedFile_Id'+n+'__c',String.valueOf(mcId));
            caseRecord.put('MD_EnclosedFile_Name'+n+'__c',mcName);
            caseRecord.put('MD_EnclosedFile_Url'+n+'__c',mcPublishedURL);
            upsert caseRecord;
            response.put('ContentVersion',cv.Id);
            response.put('mdFileId',String.valueOf(mcId));
            response.put('mdFieldUrl',mcPublishedURL);
            response.put('mdFieldName',mcName);
            response.put('statut','OK');
            return response;
            }
            // Retour inchangé: Id de la ContentVersion
            return response;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    /**
     * @description: Supprimer un fichier (ContentVersion/ContentDocument) lié à un enregistrement.
     *               - Si contentVersionId est fourni: suppression via ContentVersion -> ContentDocument.
     *               - Sinon si contentDocumentId est fourni: suppression directe du ContentDocument.
     *               La suppression du ContentDocument supprime toutes les versions et liens.
     * @return Boolean true si la suppression a réussi
     */
    @AuraEnabled
    public static Boolean deleteFile(Id contentVersionId,String token,String recordId,String n) {
        try {
            Integer nn = Integer.valueOf(n);
            Integer ligneN = nn+1;
            System.debug('contentVersionId: '+ligneN);
            Id docId;
            String responseMC;

            if (contentVersionId != null) {
                ContentVersion cv = [
                    SELECT ContentDocumentId,MD_EnclosedFile_Id__c
                    FROM ContentVersion
                    WHERE Id = :contentVersionId
                    LIMIT 1
                ];
                docId = cv.ContentDocumentId;
                responseMC = deleteFileMC(cv.MD_EnclosedFile_Id__c,token);
            } else {
                throw new AuraHandledException('Aucun identifiant fourni. Fournir contentVersionId ou contentDocumentId.');
            }
            if(responseMC == 'OK'){
                delete [SELECT Id FROM ContentDocument WHERE Id = :docId];
                Case caseRecord = new Case();
                    caseRecord.Id = recordId;
                    caseRecord.put('MD_EnclosedFile_Id'+ligneN+'__c','');
                    caseRecord.put('MD_EnclosedFile_Name'+ligneN+'__c','');
                    caseRecord.put('MD_EnclosedFile_Url'+ligneN+'__c','');
                upsert caseRecord;
                return true;
            }
            return false;
            // Supprimer le ContentDocument (supprime toutes les ContentVersion et ContentDocumentLink associés)
            

            
        } catch (DmlException dmlEx) {
            throw new AuraHandledException('Erreur de suppression du fichier: ' + dmlEx.getDmlMessage(0));
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static string deleteFileMC(String IdFileMC,String token){
        try {
            String response = 'KO';
            String updatedUrl = metaEndpoint.Valeur__c.replace('auth', 'rest');
            String endpoint = updatedUrl+'asset/v1/content/assets/'+IdFileMC;
            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setMethod('DELETE');
            req.setHeader('Content-Type', 'application/json');
		    req.setHeader('Authorization','Bearer '+token);
            
            // Exécuter la requête
            Http http = new Http();
            HTTPResponse res;
            res = http.send(req);
            if (res.getStatusCode() == 200 ) {
                response =  'OK';
            }
            return response;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}
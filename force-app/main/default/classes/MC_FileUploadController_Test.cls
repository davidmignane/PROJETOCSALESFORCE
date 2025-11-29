/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 11-19-2025
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   11-18-2025   david.diop.ext@suez.com   Initial Version
**/
@IsTest
private class MC_FileUploadController_Test {
    private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    // Utilitaire pour mocker les appels HTTP sortants

    private class MC_HttpMock implements HttpCalloutMock {
        Integer statusCode;
        String body;
        Map<String, String> headers;
        public MC_HttpMock(Integer statusCode, String body) {
            this.statusCode = statusCode;
            this.body = body;
            this.headers = new Map<String, String>{ 'Content-Type' => 'application/json' };
        }
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setHeader('Content-Type','application/json');
            res.setBody(body);
            return res;
        }
    }

    // Données de configuration Custom Metadata requises par le contrôleur
    @testSetup 
    static void setup() {
        User execUser = ILI_Cls001_Factoty_TST.createUser ('System Administrator', new Map<String, Object>{'userName'=>USERNAME});
      
        insert execUser;
        PermissionSet ps = new PermissionSet();
        String[] permissionBypass = new String[]{
            'PS_Demande_Bypass_VR','PS_EF_ByPass_VR','PS_Interlocuteur_Bypass_VR',
            'PS_Compte_Bypass_VR','PS_Flow_Compte','PS_Flow_Demande','PS_Global_FullAccess',
            'PS_Flow_EF','PS_Flow_Interlocuteur','PS_InterlocuteurPrincipal_ByPass_Flow'};
        PermissionSetAssignment[] permissionSets = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(execUser.Id,permissionBypass);
        insert permissionSets;
        System.runAs(execUser){
            Case c = new Case(Origin = 'Phone', Status = 'New', Subject = 'Test MC Upload');
            insert c;
        }
    }


    private static String sampleBase64() {
        // Petit contenu "Hello" en Base64
        return EncodingUtil.convertToHex(Blob.valueOf('Hello')); // Attention: le contrôleur attend Base64, pas hex.
    }

    private static String sampleBase64Strict() {
        return EncodingUtil.base64Encode(Blob.valueOf('Hello'));
    }

    private static void upsertTransco(String inputExt, String outputAssetTypeId) {
        // Le code requête: select Type__c, input1__c, output1__c from Transcodification__c where Type__c = 'MCContentBuilderAssetTypes' and input1__c = :extension
        // On s'assure qu'un record existe.
        Transcodification__c t = new Transcodification__c(
            Type__c = 'MCContentBuilderAssetTypes',
            Input1__c = inputExt,
            Output1__c = outputAssetTypeId
        );
        insert t;
    }

    @IsTest
    static void test_getObjectRecord_withCase_noFiles() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        Map<String, Object> resp = MC_FileUploadController.getObjectRecord(c.Id, 'Case');
        Test.stopTest();

        System.assertNotEquals(null, resp, 'La réponse ne doit pas être nulle');
        System.assert(resp.containsKey('record'), 'Doit contenir record');
        System.assert(resp.containsKey('contentVersions'), 'Doit contenir contentVersions');
        List<ContentVersion> cvs = (List<ContentVersion>) resp.get('contentVersions');
        System.assertEquals(0, cvs.size(), 'Aucun fichier lié attendu');
        SObject rec = (SObject) resp.get('record');
        System.assertEquals(c.Id, (Id) rec.get('Id'), 'Doit retourner le case demandé');
    }

    @IsTest
    static void test_getTokenMC_success() {
        // Mock HTTP 200 pour le token
        String tokenJson = '{ "access_token": "tok_test", "token_type": "bearer", "expires_in": 3600, "scope": "all" }';
        Test.setMock(HttpCalloutMock.class, new MC_HttpMock(200, tokenJson));

        // Préparer un case (car la méthode lit aussi les fichiers liés via getObjectRecord)
        Case c = [SELECT Id FROM Case LIMIT 1];

        Test.startTest();
        Map<String, Object> resp = MC_FileUploadController.getTokenMC(c.Id);
        Test.stopTest();

        System.assertEquals('tok_test', (String) resp.get('token'), 'Le token doit etre extrait');
        System.assert(resp.containsKey('record'), 'Retourne aussi le record');
        System.assert(resp.containsKey('contentVersions'), 'Retourne aussi les versions');
    }



    @IsTest
    static void test_uploadFile_fullFlow_success() {
        // Transcodification pour extension pdf
        upsertTransco('pdf', '6789');

        // Mock de l'appel MC - création d'asset
        String assetResp = '{ "id": 111, "name": "doc_test", "fileProperties": { "publishedURL": "https://cdn/mc/doc.pdf" } }';
        Test.setMock(HttpCalloutMock.class, new MC_HttpMock(201, assetResp));

        Case c = [SELECT Id FROM Case LIMIT 1];

        Test.startTest();
        Map<String, Object> resp = MC_FileUploadController.uploadFile(
            sampleBase64Strict(), 'doc_test', 'pdf', c.Id, 'tok', 1
        );
        Test.stopTest();

        System.assertEquals('OK', (String) resp.get('statut'));
        System.assertNotEquals(null, (Id) resp.get('ContentVersion'));
        System.assertEquals('111', (String) resp.get('mdFileId'));
        System.assertEquals('https://cdn/mc/doc.pdf', (String) resp.get('mdFieldUrl'));

        // Vérifie que le ContentDocumentLink est créé
        ContentDocumentLink cdl = [
            SELECT Id, LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId = :c.Id LIMIT 1
        ];
        System.assertEquals(c.Id, cdl.LinkedEntityId);

        // Vérifie que les champs dynamiques du Case sont mis à jour
        Case cReload = [SELECT Id, MD_EnclosedFile_Id1__c, MD_EnclosedFile_Name1__c, MD_EnclosedFile_Url1__c FROM Case WHERE Id = :c.Id];
        System.assertEquals('111', cReload.MD_EnclosedFile_Id1__c);
        System.assertEquals('doc_test', cReload.MD_EnclosedFile_Name1__c);
        System.assertEquals('https://cdn/mc/doc.pdf', cReload.MD_EnclosedFile_Url1__c);
    }
     @IsTest
    static void test_uploadFile_fullFlow_error() {
        // Transcodification pour extension pdf
        upsertTransco('pdf', '6789');

        // Mock de l'appel MC - création d'asset
        String assetResp = '{ "id": 111, "name": "doc_test", "fileProperties": { "publishedURL": "https://cdn/mc/doc.pdf" } }';
        Test.setMock(HttpCalloutMock.class, new MC_HttpMock(400, assetResp));

        Case c = [SELECT Id FROM Case LIMIT 1];

        Test.startTest();
        Map<String, Object> resp = MC_FileUploadController.uploadFile(
            sampleBase64Strict(), 'doc_test', 'pdf', c.Id, 'tok', 1
        );
        Test.stopTest();

    }

    @IsTest
    static void test_deleteFile_success() {
        // Préparer un case et un fichier lié
        Case c = [SELECT Id FROM Case LIMIT 1];

        // Créer une ContentVersion et la lier
        ContentVersion cv = new ContentVersion();
        cv.ContentLocation = 'S';
        cv.PathOnClient = 'file1.txt';
        cv.VersionData = Blob.valueOf('abc');
        cv.Title = 'file1';
        cv.MD_EnclosedFile_Id__c = '222'; // correspondra à l'ID MC supprimé
        insert cv;

        Id docId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;

        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = docId;
        cdl.LinkedEntityId = c.Id;
        cdl.ShareType = 'I';
        insert cdl;

        // Mock suppression côté MC OK
        Test.setMock(HttpCalloutMock.class, new MC_HttpMock(200, '{}'));

        Test.startTest();
        Boolean ok = MC_FileUploadController.deleteFile(cv.Id, 'tok', c.Id, String.valueOf(0));
        Test.stopTest();

        System.assertEquals(true, ok, 'La suppression doit renvoyer true');

        // Vérifier que le ContentDocument a été supprimé
        Boolean exists = [SELECT count() FROM ContentDocument WHERE Id = :docId] > 0;
        System.assertEquals(false, exists, 'Le ContentDocument doit être supprimé');

        // Vérifier reset des champs dynamiques
        Case cReload = [SELECT Id, MD_EnclosedFile_Id1__c, MD_EnclosedFile_Name1__c, MD_EnclosedFile_Url1__c FROM Case WHERE Id = :c.Id];
        System.assertEquals(null, cReload.MD_EnclosedFile_Id1__c);
        System.assertEquals(null, cReload.MD_EnclosedFile_Name1__c);
        System.assertEquals(null, cReload.MD_EnclosedFile_Url1__c);
    }

    @IsTest
    static void test_deleteFile_failure_whenMCRefused() {
        // Préparer un case et un fichier lié
        Case c = [SELECT Id FROM Case LIMIT 1];

        ContentVersion cv = new ContentVersion();
        cv.ContentLocation = 'S';
        cv.PathOnClient = 'file2.txt';
        cv.VersionData = Blob.valueOf('xyz');
        cv.Title = 'file2';
        cv.MD_EnclosedFile_Id__c = '777';
        insert cv;

        Id docId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;

        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = docId;
        cdl.LinkedEntityId = c.Id;
        cdl.ShareType = 'I';
        insert cdl;

        // Mock suppression MC qui renvoie non-200
        Test.setMock(HttpCalloutMock.class, new MC_HttpMock(500, '{"error":"fail"}'));

        Test.startTest();
        Boolean ok = MC_FileUploadController.deleteFile(cv.Id, 'tok', c.Id, '0');
        Test.stopTest();

        System.assertEquals(false, ok, 'Doit renvoyer false si MC KO');

        // Vérifier que le document existe toujours
        Boolean exists = [SELECT count() FROM ContentDocument WHERE Id = :docId] > 0;
        System.assertEquals(true, exists, 'Le document ne doit pas être supprimé');
    }
}
/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public with sharing class ApexAction_AffichageDossier { 
    
    // From the flow
    public class Requests {
        @InvocableVariable(label = 'Liste des dossiers')
        public List<Dossier> ListDossiers; 
        @InvocableVariable(label = 'Liste des ATs')
        public List<ATS> ListATS; 
    }
    
    // To the flow
    public class Results {
        @InvocableVariable
        public String outputString;
    }
    
    // Format the Case values for a seemless display in a screenflow
    @InvocableMethod
    public static List<Results> formatDossier(List<Requests> requestList) {
        
        List<Results> resultList = new List<Results>();
        
        // Bulkify proccessing of multiple requests
        for (Requests r : requestList) {
            
            // Get Input Value(s)
            List<Dossier> dossierList = r.ListDossiers;
            List<ATS> atsList = new List<ATS>();
            if(r.ListATS != NULL){
                atsList = r.ListATS;
            }
            
            // Map the ATS
            Map<String, List<ATS>> atsMap = new Map<String, List<ATS>>();
            for(ATS a : atsList){
                if(!atsMap.keySet().contains(a.idDossier)){
                    atsMap.put(a.idDossier, new List<ATS>());
                }
                atsMap.get(a.idDossier).add(a);
            }
            
            String s = '';
            String style = 'style="text-align: center; vertical-align: middle; border: 1px solid black;"';
            System.debug('######### dossierList '+dossierList.size() + 'id dossier '+dossierList[0].idDossier);
            if (dossierList.size() == 1 && 
                dossierList[0].idDossier == NULL ) {
                s += '\n'+'  Ce tableau ne contient aucune données à afficher '+ '\n';
            }
            else {
                Integer i = 0;
                
                for(Dossier d : dossierList){
                    
                    if(i > 0 && i < dossierList.size()){
                        s += '\n\n<p style="text-align:center">-----------------------------------</p>\n';
                    }
                    i++;
                    
                    s += '<strong>ID DOSSIER ODY</strong> : ' + d.idDossier + '\n';
                    s += '<strong>Date de création</strong> : ' + d.dateHeureCreationDossier + '\n';
                    s += 'Statut : <span' + (d.descrCodeStatutDossier == 'En cours' ? ' style="color: red"' : '') + '>' + d.descrCodeStatutDossier + '</span>\n';
                    s += 'Type / Sous-famille : <strong>' + d.typeDeDossier + (d.libelleSousFamille != NULL ? ' / ' + d.libelleSousFamille + '</strong>\n' : '</strong>\n');
                    s += 'Date de dernière mise à jour : ' + d.dateHeureMajDossier + '\n';
                    s += 'Nature : ' + d.natureDossier + '\n';
                    s += '<strong>Commentaire : ' + d.commentaire + '</strong>';
                    
                    if(atsMap.keySet().contains(d.idDossier) &&
                       atsMap.get(d.idDossier).size() > 0){
                           s += '\n\n';
                           s += 'ATs ouverte(s) et associée(s) au dossier \n\n';
                           
                           s += '<table ' + style + '><thead><tr>' + 
                               '<th ' + style + '>ID AT</th>' + 
                               '<th ' + style + '>Type activité</th>' + 
                               '<th ' + style + '>ID RAP</th>' + 
                               '<th ' + style + '>Code INSEE</th>' + 
                               '<th ' + style + '>Code Hexavia</th>' + 
                               '<th ' + style + '>ID PDS</th>' + 
                               '<th ' + style + '>Date Prévisionnelle</th>' + 
                               '</tr></thead>' + 
                               '<tbody>';
                           
                           for(ATS a : atsMap.get(d.idDossier)){
                               
                               s += '<tr><td ' + style + '>' + '<a href="' + a.urlAts + '">' + a.idAt + '</a>' +
                                   '</td><td ' + style + '>' + a.typeAt + 
                                   '</td><td ' + style + '>' + a.idRap + 
                                   '</td><td ' + style + '>' + a.codeInsee + 
                                   '</td><td ' + style + '>' + a.codeHexavia + 
                                   '</td><td ' + style + '>' + a.idPds + 
                                   '</td><td ' + style + '>' + a.dateHeurePrevisionnelleAt + '</td></tr>';
                           }
                           s += '</tbody></table>';
                       }
                }
            }
            
            // Set Output Values
            Results response = new Results();
            response.outputString = s;
            resultList.add(response);
        }
        
        // Return values back to the Flow
        return resultList;
    }
}
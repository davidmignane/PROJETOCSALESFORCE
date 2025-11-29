/**
 * @description       : 
 * @author            : siwar ben hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public with sharing class  OutputEcheancier {
    
    // From the flow
    public class Requests {
        @InvocableVariable(label = 'Liste des échéances paeiment')
        public List<EcheancierPaimentCollection> ListEcheancierPaiement;
        
        @InvocableVariable(label = 'Liste des échéances Mensuelle')
        public List<EcheancierMensuCollection> ListEcheancierMensu;
    }
    
    // To the flow
    public class Results {
        @InvocableVariable
        public String outputStringEcheancier;
    }
    
    @InvocableMethod
    public static List<Results> OutputEcheancierEF(List<Requests> requestList) {
        
        List<Results> resultList = new List<Results>();
        for (Requests r : requestList) {
            
            List<EcheancierPaimentCollection> echeancierListPaiement = r.ListEcheancierPaiement;
            List<EcheancierMensuCollection> EcheancierListMensu = r.ListEcheancierMensu;
            
            String s = '<table style="text-align: center; vertical-align: middle;"><thead><tr>' + 
                '<th style="text-align: center; vertical-align: middle;">Date</th>' + 
                '<th style="text-align: center; vertical-align: middle;">Montant</th>' + 
                '</tr></thead>' + 
                '<tbody>';
            
            if (EcheancierListMensu != null){
                for(EcheancierMensuCollection e : EcheancierListMensu){
                    s += '<tr><td style="text-align: center; vertical-align: middle;">' + e.dateEcheance + 
                        '</td><td style="text-align: center; vertical-align: middle;">' + e.montantEcheance + '</td></tr>';  
                }
                s += '</tbody></table>' + '|';
            } else if (echeancierListPaiement != null){
                String type = '';
                for(EcheancierPaimentCollection e : echeancierListPaiement){
                    if(e.Type != NULL){
                        type = e.Type;
                    } else {
                        s += '<tr><td style="text-align: center; vertical-align: middle;">' + e.dateEcheance + 
                            '</td><td style="text-align: center; vertical-align: middle;">' + e.montantEcheance + '</td></tr>'; 
                    }
                }
                s += '</tbody></table>|';
                s += 'Type : ' + type + '|';  
            } else {
                s = '\n'+'  Pas d\'échéance à afficher |';
            }
            s += 'Date de dernière mise à jour : '+ Date.today().format();
            
            // Set Output Values
            Results response = new Results();
            response.outputStringEcheancier = s;
            resultList.add(response);
        }
        
        // Return values back to the Flow
        return resultList;
    }
}
/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 03-13-2025
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   03-12-2025   david.diop.ext@suez.com   Initial Version
**/
public  class ActeursRelationList {  
    @AuraEnabled  
    public String idActeur;
    @AuraEnabled 
    public String typeRelation;
    @AuraEnabled 
    public String idSalesforce;
    
    public ActeursRelationList(String idActeur,String typeRelation,String idSalesforce){
        this.idActeur = idActeur;
        this.typeRelation = typeRelation;
        this.idSalesforce = idSalesforce;
    }
    public ActeursRelationList() {}  
}
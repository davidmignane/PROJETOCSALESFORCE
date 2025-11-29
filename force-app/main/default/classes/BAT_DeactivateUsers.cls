/**
 * @description       :
 * @author            : david.diop.ext@suez.com
 * @group             :
 * @last modified on  : 11-06-2024
 * @last modified by  : David mignane DIOP
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   11-04-2024   david.diop.ext@suez.com   Initial Version
 **/
global class BAT_DeactivateUsers implements Database.Batchable<SObject> {
    public Integer limitList;
    public Map<String, String> profileMap;
    public BAT_DeactivateUsers(Integer limitList,Map<String, String> profileMap){
        this.limitList = limitList ;
        this.profileMap = profileMap;
    }
    //Récupèrer les Utilisateurs actifs dans la sandbox
    global Database.querylocator start(Database.BatchableContext bc){
        Set<String> profileNames = profileMap.keySet();
        List<String> quotedProfileNames =  new List<String>();
        for(String profileName:profileNames){
            quotedProfileNames.add('\''+String.escapeSingleQuotes(profileName)+'\'');
        }
        String formattedProfileNames = '('+String.join(quotedProfileNames, ',')+')';
        String query = 'SELECT id,Name,Profile.Name,UserRole.Name,IsActive,Alias '+
            'FROM User '+
            'WHERE IsActive=true '+
            'AND Profile.Name IN'+ formattedProfileNames+' LIMIT '+limitList;
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<User> userList){
        for(User user:userList){
            user.IsActive  = false;
        }
        try{
            update userList;
        }catch(Exception e){
            system.debug('error:'+e.getMessage());
        }
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('##### BATCH DONE EXECUTING #####');
    }
}
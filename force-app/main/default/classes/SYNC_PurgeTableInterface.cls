/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 07-24-2023
 * @last modified by  : David Mignane Diop
 * 
 * TSJ : 2023-08-11 : "Max 2000 occ. by batch"
**/
public with sharing class SYNC_PurgeTableInterface implements Schedulable {
    public String interfaceSObjectName;
    public SYNC_PurgeTableInterface(String entity) {
        this.interfaceSObjectName = entity;
    }

    public void execute(SchedulableContext sc){  
        BAT_PurgeTableInterface accuse = new BAT_PurgeTableInterface(interfaceSObjectName);
            Database.executeBatch(accuse, 2000);
    }
}
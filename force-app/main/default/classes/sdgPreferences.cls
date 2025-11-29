/*
Sortable Data Grid
Copyright © Felix Lindsay 21 November 2017
flindsay@gmail.com
All rights reserved
*/
public class sdgPreferences {

    public static sdgRequest GenerateRequestWithFilters(SDG sdg, String ParentRecordID, String SDGTag)
    {

        //Create a request:
        SDGRequest req = new SDGRequest();
        req.ParentRecordID = ParentRecordID;
        req.SDGTag = SDGTag;

        system.debug('sdgPreferences:GenerateRequestWithFilters');
        if (sdgSecurity.CanQuery('sdgPreferences:GenerateRequestWithFilters', 'SDG_Preferences__c', 'filters__c', '', sdgNamespaceUtility.GetNamespace(),false))
        {
            if (sdg.InternalData != null)
            {
                if (sdg.internalData.sUniqueKey!=null)
                {
                //Get the user preferences
                List<SDG_Preferences__c> oldpref= [select filters__c from SDG_Preferences__c where user__c = :UserInfo.getUserID() and sdgKey__c = :sdg.InternalData.sUniqueKey];
                if (oldpref.size()>0)
                {
                    try
                    {
                        system.debug('sdgPreferences:GenerateRequestWithFilters: retrieving filters');
                        req.filters = (List<SDGFilter>)JSON.deserialize(oldpref[0].filters__c, List<SDGFilter>.class);
                        Map<String, SDGFilter> mpFilters = new Map<String, SDGFilter>();
                        for (SDGFilter filter : req.filters)
                        {
                            mpFilters.put(filter.SDGFieldID, filter);
                        }
                        for(SDGField field : sdg.SDGFields)
                        {
                            if (mpFilters.containsKey(field.ID))
                                field.Preferences = mpFilters.get(field.ID);
                        }

                    }
                    catch(exception ex)
                    {
                        //ignore this - caused by invalid/out of date filters usually
                    }
                }
                }
            }
        }
        return req;
    }

    public static void SaveFilters(SDGRequest request, String sUniqueKey)
    {
        //Save the Filters:
        Boolean canSavePreferences =schema.SObjectType.SDG_Preferences__c.isCreateable() && schema.sObjectType.SDG_Preferences__c.isDeletable() && schema.sobjecttype.SDG_Preferences__c.fields.User__c.isCreateable() && Schema.SObjectType.SDG_Preferences__c.fields.Filters__c.isCreateable() && Schema.SObjectType.SDG_Preferences__c.fields.sdgKey__c.isCreateable();
        if (canSavePreferences)
        {
            String filters = JSON.serialize(request.Filters);
            SDG_Preferences__c pref = new SDG_Preferences__c();
            pref.User__c = UserInfo.getUserId();
            pref.Filters__c = filters;
            pref.sdgKey__c = sUniqueKey;
            if (String.isNotBlank(sUniqueKey))
            {
                    try
                    {
                        //Can't upsert using multiple columns so delete existing
                        if ( SDGSecurity.canQuery('sdgPreferences:SaveFilters', 'SDG_Preferences__c','filters__c,user__c,sdgKey__c', '',sdgNamespaceUtility.GetNamespace(), false))
                        {

                                List<SDG_Preferences__c> oldpref= [select id from SDG_Preferences__c where user__c = :UserInfo.getUserID() and sdgKey__c = :sUniqueKey];
                                if (Schema.sObjectType.SDG_Preferences__c.isDeletable())
                                {
                                    delete oldpref;
                                }
                                if (Schema.sObjectType.SDG_Preferences__c.isCreateable())
                                {
                                    insert pref;
                                }
                        }
                    }
                    catch (DMLException ex)
                    {
                        //this is probably a race condition on aura calls so ignore
                        system.debug('sdgPreferences:SaveFilters: DMLException - ignoring');
                    }

            }
        }
    }
}
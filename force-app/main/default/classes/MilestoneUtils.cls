public class MilestoneUtils {
    public static void completeMilestone(List<Id> caseIds, String milestoneName, DateTime complDate) {  
        List<CaseMilestone> cmsToUpdate = [SELECT Id, completionDate,IsCompleted 
                                           FROM CaseMilestone cm 
                                           WHERE caseId in :caseIds 
                                           //AND TargetDate >: system.now()
                                           AND completionDate = NULL
                                           AND IsCompleted = false];
       
        if (cmsToUpdate.isEmpty() == false){
            for (CaseMilestone cm : cmsToUpdate){
                System.debug('test');
                cm.completionDate = complDate;
            }
            update cmsToUpdate;
        }
    }
}
trigger CaseTrigger on Case (after update) {
    DateTime completionDate = System.now();
    List<Id> updateCases = new List<Id>();
    for (Case c : Trigger.new){
        
        if(c.TransfertBackOffice__c == true && 
           (c.Status == 'Clôturée traitée avec contact sortant' || 
            c.Status == 'Clôturée Traitée sans contact sortant') &&
           (Trigger.oldMap.get(c.id).TransfertBackOffice__c != c.TransfertBackOffice__c ||
            Trigger.oldMap.get(c.id).Status != c.Status)){
                updateCases.add(c.Id);
            }
    }
    if (updateCases.isEmpty() == false){
        milestoneUtils.completeMilestone(updateCases, 'Resolution Time', completionDate);
    }
}
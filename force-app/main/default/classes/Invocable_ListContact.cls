public class Invocable_ListContact {

    public class InputWrapper {
        @InvocableVariable(required=true)
        public Id accountId;
    }

    public class OutputWrapper {
        @InvocableVariable
        public List<Id> contactIds;
    }

    @InvocableMethod(label='Get Contact Ids for Account')
    public static List<OutputWrapper> getContacts(List<InputWrapper> inputs) {
        List<OutputWrapper> results = new List<OutputWrapper>();

        for (InputWrapper input : inputs) {
            List<Id> ids = new List<Id>();

            for (AccountContactRelation acr : [
                SELECT ContactId FROM AccountContactRelation WHERE AccountId = :input.accountId
            ]) {
                if (acr.ContactId != null) {
                    ids.add(acr.ContactId);
                }
            }

            // Très important : on ajoute 1 sortie par entrée
            OutputWrapper ow = new OutputWrapper();
            ow.contactIds = ids;
            results.add(ow);
        }

        return results;
    }
}
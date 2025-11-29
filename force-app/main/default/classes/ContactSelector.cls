/**
 * @description       : Use this class to create method to retrieve data from contact object
 * @author            : Khalidou I. Sow BA
 * @group             : 
 * @last modified on  : 02-09-2023
 * @last modified by  : Khalidou I. Sow BA
 * Modifications Log
 * Ver   Date         Author               Modification
 * 1.0   02-09-2023   Khalidou I. Sow BA   Initial Version
**/
public with sharing class ContactSelector {
    
    /**
     * 
     * FIND CONTACT BY EMAIL
     */
    public static List<Contact> findContactByEmail(String email) {
        return [ SELECT ID,NAME,AccountId FROM CONTACT WHERE Email =:email WITH SECURITY_ENFORCED limit 2 ];
    }
}
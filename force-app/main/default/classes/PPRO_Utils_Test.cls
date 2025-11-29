@isTest
private class PPRO_Utils_Test {
    
    @isTest
    static void testGetAllCmdtAsMapByDeveloperNameWithValidType() {
        Test.startTest();
        
        // Test with a valid registered custom metadata type
        Map<String, Map<String, Object>> result = PPRO_Utils.getAllCmdtAsMapByDeveloperName('PPRO_MDT003_CompanyBrands__mdt');
        
        // Should not be null and should be empty initially (no records)
        System.assertNotEquals(null, result);
        Test.stopTest();
    }
    
    @isTest
    static void testGetAllCmdtAsMapByDeveloperNameWithInvalidType() {
        Test.startTest();
        
        // Test with an unregistered custom metadata type
        Map<String, Map<String, Object>> result = PPRO_Utils.getAllCmdtAsMapByDeveloperName('SomeUnregisteredType__mdt');
        
        // Should return empty map
        System.assertNotEquals(null, result);
        System.assertEquals(0, result.size());
        Test.stopTest();
    }
    
    @isTest
    static void testGetAllCmdtAsMapByDeveloperNameWithBlankInput() {
        Test.startTest();
        
        // Test with blank input
        Map<String, Map<String, Object>> result = PPRO_Utils.getAllCmdtAsMapByDeveloperName('');
        
        // Should return empty map
        System.assertNotEquals(null, result);
        System.assertEquals(0, result.size());
        
        // Test with null input
        result = PPRO_Utils.getAllCmdtAsMapByDeveloperName(null);
        System.assertNotEquals(null, result);
        System.assertEquals(0, result.size());
        Test.stopTest();
    }
    
   
}
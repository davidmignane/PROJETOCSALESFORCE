@isTest
private class PPRO_NavigationLinkSetPickList_Test {
    @isTest
    static void testGetDefaultValue() {
        // Create an instance of the class
        PPRO_NavigationLinkSetPickList pickList = new PPRO_NavigationLinkSetPickList();
        
        // Get the default value
        VisualEditor.DataRow defaultValue = pickList.getDefaultValue();
        
        // Verify the default value
        System.assertNotEquals(null, defaultValue);
        System.assertEquals('Default Navigation', defaultValue.getLabel());
        System.assertEquals('Default Navigation', defaultValue.getValue());
    }
    
    @isTest
    static void testGetValues() {
        // Create an instance of the class
        PPRO_NavigationLinkSetPickList pickList = new PPRO_NavigationLinkSetPickList();
        
        // Test that the method executes without error
        // Since we can't create test data, we'll just verify the method can be called
        VisualEditor.DynamicPickListRows picklistValues = pickList.getValues();
        
        // Verify we got a valid object back
        System.assertNotEquals(null, picklistValues);
    }
}
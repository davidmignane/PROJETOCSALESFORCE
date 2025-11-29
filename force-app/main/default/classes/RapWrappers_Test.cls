@isTest public with sharing class RapWrappers_Test {
    @IsTest
    static void addressWrapperTest(){
        Test.startTest();
            RapWrappers.AdressWrapper address = new RapWrappers.AdressWrapper().parse(TestDataFactory.getAddVerifyJson());
            System.assert(address.addaddressResponse.address.size() > 0 );             
        Test.stopTest();
        
    }

    @IsTest
    static void cityWrapperTest(){
        Test.startTest();
            RapWrappers.CityWrapper cities = new RapWrappers.CityWrapper().parse(TestDataFactory.getCityJson());
            System.assert(cities.cities.city.size() > 0 );             
        Test.stopTest();
    }
        
    @IsTest
    static void streetWrapperTest(){
        Test.startTest();
            RapWrappers.StreetWrapper streets = new RapWrappers.StreetWrapper().parse(TestDataFactory.getSteetJson());
            System.assert(streets.Streets.Street.size() > 0 );             
        Test.stopTest();
    }
}
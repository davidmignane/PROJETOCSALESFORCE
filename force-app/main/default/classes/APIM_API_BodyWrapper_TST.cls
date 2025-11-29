@isTest
public with sharing class APIM_API_BodyWrapper_TST {
    //@isTest
    public static void testMethode(){
      Test.startTest();
      APIM_API_BodyWrapper[]  wrapperlist = new APIM_API_BodyWrapper[]{};
      APIM_API_BodyWrapper wrapper = new APIM_API_BodyWrapper();
      wrapperlist.add(wrapper);
      wrapper.Objet = 'object';
      wrapper.CodeSysteme='302';
      wrapper.IdMessage='343939';
      wrapper.CodeRetour='02';
      wrapper.CodeErreur='1';
      wrapper.LibelleErreur='test';
      System.Assert.areEqual(1, wrapperlist.size());

      Test.stopTest();
    }
}
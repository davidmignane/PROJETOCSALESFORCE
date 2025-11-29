/**
 * @description       : Classe de test de translate des caractères spéciaux
 * @author            : AMARA DIABATE
 * @group             : 
 * @last modified on  : 12-07-2024
 * @last modified by  : AMARA DIABATE
**/
@isTest
public class TranslateAccentTest {
    
   // @isTest
    static void TextTranslateSuccess(){
        Test.startTest();
        	system.assertEquals('Hello est a l ecole ', TranslateAccent.removeDiacritics('Ḧéļḻṏ est à l\'ecole-'));
        Test.stopTest();
    }

    @isTest
    static void TextTranslateInvocableSuccess(){
        Test.startTest();
        string q= 'Ḧéļḻṏ est à l\'ecole';
        List<TranslateAccent.Requests> ListInput = new  List<TranslateAccent.Requests>();
        List<TranslateAccent.Results> Listresult = new  List<TranslateAccent.Results>();
        TranslateAccent.Requests input =new TranslateAccent.Requests();
        input.inputText=q;
        ListInput.add(input);
        Listresult = TranslateAccent.InvoceRemoveDiacritics(ListInput);
        	system.assertEquals('Hello est a l ecole', Listresult[0].outputText);
        Test.stopTest();
    }

}
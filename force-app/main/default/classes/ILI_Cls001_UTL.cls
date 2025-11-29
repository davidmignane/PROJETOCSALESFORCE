/**
 * @Auhtor Madicke BALDE
 * @date 30/07/2025
 * @description Classe Uitlitaire
 */
public with sharing class ILI_Cls001_UTL {
    static Integer s_num = 1;
    
    public static String getFakeId(Schema.SObjectType sot){
         String result = String.valueOf(s_num++);
         return sot.getDescribe().getKeyPrefix() + '0'.repeat(12-result.length()) + result;
    }

   
}
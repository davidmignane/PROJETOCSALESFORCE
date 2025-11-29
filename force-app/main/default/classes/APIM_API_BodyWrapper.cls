/**
 * @description       : 
 * @author            : Maissa Seck
 * @group             : 
 * @last modified on  : 10-26-2022
 * @last modified by  : Maissa Seck
**/
public with sharing class APIM_API_BodyWrapper {
		public String Objet;	//{Objet}
		public String CodeSysteme;	//{Sys}
		public String IdMessage;	//{IdMsg}
		public String CodeRetour;	//{Statut}
		public String CodeErreur;	//{CodeErr}
		public String LibelleErreur; //{MsgErr}

		public APIM_API_BodyWrapper(){}
		
}
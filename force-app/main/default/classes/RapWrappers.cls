/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 10-02-2025
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   10-17-2024   david.diop.ext@suez.com   Initial Version
**/
public with sharing class RapWrappers {

    public class CityWrapper {
        public Cities cities;
        public CityWrapper parse(String json){
            return (CityWrapper) System.JSON.deserialize(json, CityWrapper.class);
        }
    }

    public class StreetWrapper{
        public Streets Streets;

        public StreetWrapper parse(String json){
            return (StreetWrapper) System.JSON.deserialize(json, StreetWrapper.class);
        }
    }

    public class AdressWrapper{
        public addaddressResponse addaddressResponse;
        public normalizedAddressResponse normalizedAddressResponse;
        public Integer responseCode;
        
        public AdressWrapper parse(String json){
            return (AdressWrapper) System.JSON.deserialize(json, AdressWrapper.class);
        }
    }

    public class Cities {
        public List<city> city;
    }

    public class city {
        public String countryCode;	//FRA
        public String zipCity;	//31400 TOULOUSE
        public String languageCode;	//fr
        public String city;	//TOULOUSE
        public String cityFlags;	//0
        public String inseeCode;	//31555
        public String cityInfo2;
        public String postalCode;	//31400
        public String qualityCode;	//42
        public String zipCode;	//92800
        public String cityName;	//92800
        public String cityComplement;
    }

    public class Streets {
        public Street[] Street;
    }

    public class Street {
        public String countryCode;	//FRA
        public String streetCity;	//RUE ROQUE DE FILLOL	92800	PUTEAUX
        public String languageCode;	//fr
        public String city;	//PUTEAUX
        public String inseeCode;	//92062
        public String cityComplement;
        public String zipCode;	//92800
        public String qualityCode;	//53
        public String streetFlags;
        public String hexaviaCode;	//01751453
        public String streetInfo1;	//FILLOL
        public String streetInfo2;	//ROQUE DE
        public String streetName;	//RUE ROQUE DE FILLOL
        public String streetNumber;
        //public String streetNumberExt;   // A modifier avec streetExt  streetExt
        public String streetExt;   // A modifier avec streetExt  
        public String streetComplement;
        public String streetType;	//RUE
    }

    public class addaddressResponse {
        public String returnCode;	//00101
        public String returnMessage;	//Recherche effectuÃ©e avec succÃ¨s
        public Integer numberResults;	//4
        public address[] address;
    }

    public class normalizedAddressResponse {
        public String returnCode;	//00101
        public String returnMessage;	//Recherche effectuÃ©e avec succÃ¨s
        public Integer numberResults;	//4
        public address address;
    }

    public class address {
        public String IdRAP;	//43233274
        public String addressStatus;	//NORMALISE
        public String temporaryAddress;	//N
        public name name;
        public street street;
        public city city;
        public String country;	//FRANCE
        public String language;	//FRA
        public boolean isDirectSave;
        public String QualityCode;
    }

    class name {
        public String nameComplement;	//MME LEFLAIVE CAROLINE
    }

}
public with sharing class PPRO_ManagedContentController {
    @AuraEnabled(cacheable=true)
    public static Map<String, ConnectApi.ManagedContentNodeValue> getContent(
        String contentId,
        Integer page,
        Integer pageSize,
        String language,
        String filterby
    ) {
        try {
            String networkId = Network.getNetworkId();
            //System.debug('###### ');
            System.debug('networkId  2: ' + networkId);
            System.debug('contentId  2: ' + contentId);
            ConnectApi.ManagedContentVersionCollection contentCollection = ConnectApi.ManagedContent.getManagedContentByContentKeys(
                networkId,
                new List<String>{ contentId },
                0,
                1,
                language,
                'cms_image',
                false
            );
            System.debug('contentCollection : ' + contentCollection);
            System.debug('Network.getNetworkId() : ' + Network.getNetworkId());
            return contentCollection.items[0].contentNodes;
        } catch (ConnectApi.ConnectApiException e) {
            System.debug('Error Message : ' + e);
            Map<String, ConnectApi.ManagedContentNodeValue> mcnvMap = new Map<String, ConnectApi.ManagedContentNodeValue>();
            return mcnvMap;
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<ConnectApi.ManagedContentVersion> getContentList(
        Integer page,
        Integer pageSize,
        String language,
        String filterby
    ) {
        try {
            String networkId = Network.getNetworkId();
            ConnectApi.ManagedContentVersionCollection contentCollection = ConnectApi.ManagedContent.getAllManagedContent(
                networkId,
                page,
                pageSize,
                language,
                filterby
            );
            return contentCollection.items;
        } catch (ConnectApi.ConnectApiException e) {
            System.debug('Error Message : ' + e);
            List<ConnectApi.ManagedContentVersion> mcnvMap = new List<ConnectApi.ManagedContentVersion>();
            return mcnvMap;
        }
    }


    public static List<CMSContent> getCollectionCMSContent(ConnectApi.ManagedContentCollectionItems data, String channelId) {
        try {
            
            List<CMSContent> CMSContents = new List<CMSContent>();
            
            CMSContent CMSContentObj = new CMSContent();
            CMSContentObj.contentKey = data.collectionKey;
            CMSContentObj.contentType = data.collectionType.fullyQualifiedName;
            CMSContentObj.mainTitle = data.title;
            //CMSContentObj.unauthenticatedUrl = data.urlName;
            
            list<ContentItem> ContentItemsObjList = new list<ContentItem> ();
            for(ConnectApi.ManagedContentCollectionItem item: data.items){
               
                ContentItem ContentItemObj = new ContentItem();
                ContentItemObj.key = item.id;
                ContentItemObj.title = item.name;
                ConnectApi.ManagedContentDeliveryDocument newsData = ConnectApi.ManagedContentDelivery.getManagedContentForSite(channelId, item.id, true);
                String.ValueOf(newsData?.contentBody?.get('body'));
                ContentItemObj.body = String.ValueOf(newsData?.contentBody?.get('body'));
                ContentItemsObjList.add(ContentItemObj);
            }

            CMSContentObj.ContentItems = ContentItemsObjList;
            CMSContents.add(CMSContentObj);        
            
            return CMSContents;
        }catch(Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
     public class CMSContent {
        @AuraEnabled public string contentKey {get; set;}
        @AuraEnabled public string contentType {get; set;}
        @AuraEnabled public String mainTitle {get; set;}
        @AuraEnabled public list<ContentItem> ContentItems {get; set;}
    }
    public class ContentItem {
        @AuraEnabled public string key {get; set;}
        @AuraEnabled public String title {get; set;}
        @AuraEnabled public String body {get; set;}
    }
    
    @AuraEnabled
    public static List<CMSContent> getCmsContentCollection(String siteId,String  collectionKeyOrId ){
        try {
                ConnectApi.ManagedContentCollectionItems data = 			 
                ConnectApi.ManagedContentDelivery.getCollectionItemsForSite(siteId,collectionKeyOrId,null);

                List<CMSContent> CMSContents = getCollectionCMSContent(data, siteId);
                return CMSContents;

        } catch (Exception e) {
             throw new AuraHandledException(e.getMessage());
        }
     
    }
}
/**
 * Copyright (c) 2012, FinancialForce.com, inc
 * All rights reserved.
 *
 * Redistribution and use in source and binary forms, with or without modification, 
 *   are permitted provided that the following conditions are met:
 *
 * - Redistributions of source code must retain the above copyright notice, 
 *      this list of conditions and the following disclaimer.
 * - Redistributions in binary form must reproduce the above copyright notice, 
 *      this list of conditions and the following disclaimer in the documentation 
 *      and/or other materials provided with the distribution.
 * - Neither the name of the FinancialForce.com, inc nor the names of its contributors 
 *      may be used to endorse or promote products derived from this software without 
 *      specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND 
 *  ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES 
 *  OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL 
 *  THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, 
 *  EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS
 *  OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY
 *  OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 *  ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
**/

/**
 * This is a dummy test class to obtain 100% coverage for the generated WSDL2Apex code, it is not a funcitonal test class
 **/ 
@isTest  
private class MetadataServiceTest
{    
    /**
     * Dummy Metadata API web service mock class (see MetadataCreateJobTest.cls for a better example)
     **/
	private class WebServiceMockImpl implements WebServiceMock 
	{
		public void doInvoke(
			Object stub, Object request, Map<String, Object> response,
			String endpoint, String soapAction, String requestName,
			String responseNS, String responseName, String responseType) 
		{
			if(request instanceof MetadataService.checkDeployStatus_element)
				response.put('response_x', new MetadataService.checkDeployStatusResponse_element());
			else if(request instanceof MetadataService.listMetadata_element)
				response.put('response_x', new MetadataService.listMetadataResponse_element());
			else if(request instanceof MetadataService.checkRetrieveStatus_element)
				response.put('response_x', new MetadataService.checkRetrieveStatusResponse_element());
			else if(request instanceof MetadataService.describeMetadata_element)
				response.put('response_x', new MetadataService.describeMetadataResponse_element());
			else if(request instanceof MetadataService.deploy_element)
				response.put('response_x', new MetadataService.deployResponse_element());
            else if(request instanceof MetadataService.updateMetadata_element)
                response.put('response_x', new MetadataService.updateMetadataResponse_element());
            else if(request instanceof MetadataService.renameMetadata_element)
                response.put('response_x', new MetadataService.renameMetadataResponse_element());
            else if(request instanceof  MetadataService.cancelDeploy_element)
                response.put('response_x', new MetadataService.cancelDeployResponse_element());
            else if(request instanceof  MetadataService.upsertMetadata_element)
                response.put('response_x', new MetadataService.upsertMetadataResponse_element());
            else if(request instanceof  MetadataService.createMetadata_element)
                response.put('response_x', new MetadataService.createMetadataResponse_element());
            else if(request instanceof MetadataService.describeValueType_element)
                response.put('response_x', new MetadataService.describeValueTypeResponse_element());
            else if(request instanceof MetadataService.checkRetrieveStatus_element)
                response.put('response_x', new MetadataService.checkRetrieveStatusResponse_element());
			return;
		}
	}    
		
	@IsTest
	private static void coverGeneratedCodeCRUDOperations()
	{	
    	// Null Web Service mock implementation
        System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        // Only required to workaround a current code coverage bug in the platform
        MetadataService metaDataService = new MetadataService();
        // Invoke operations     
        Test.startTest();    
        MetadataService.MetadataPort metaDataPort = new MetadataService.MetadataPort();
        Test.stopTest();
	}
	
	@IsTest
    private static void coverGeneratedCodeFileBasedOperations1()
    {    	
    	// Null Web Service mock implementation
        System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        // Only required to workaround a current code coverage bug in the platform
        MetadataService metaDataService = new MetadataService();
        // Invoke operations    
        Test.startTest();     
        MetadataService.MetadataPort metaDataPort = new MetadataService.MetadataPort();
        metaDataPort.updateMetadata(null);
        Test.stopTest();
    }
        
	@IsTest
    private static void coverGeneratedCodeTypes()
    {    	       
        // Reference types
        Test.startTest();
        new MetadataService();
        new MetadataService.listMetadataResponse_element();
        new MetadataService.RecordTypeTranslation();
        new MetadataService.checkDeployStatus_element();
        new MetadataService.CodeCoverageWarning();
        new MetadataService.FlowApexPluginCall();
        new MetadataService.FlowInputValidationRule();
        new MetadataService.FlowFormula();
        new MetadataService.PasswordPolicies();
        new MetadataService.QueueSobject();
        new MetadataService.PicklistValueTranslation();
        new MetadataService.CustomDataType();
        new MetadataService.PrimaryTabComponents();
        new MetadataService.WorkflowEmailRecipient();
        new MetadataService.DescribeMetadataResult();
        new MetadataService.RecordType();
        new MetadataService.Scontrol();
        new MetadataService.FilterItem();
        new MetadataService.ReportFilter();
        new MetadataService.LogInfo();
        new MetadataService.Layout();
        new MetadataService.WebLink();
        new MetadataService.FlowElement();
        new MetadataService.ObjectNameCaseValue();
        new MetadataService.ReportTypeColumn();
        new MetadataService.CallOptions_element();
        new MetadataService.FlowRule();
        new MetadataService.CustomSite();
        new MetadataService.describeMetadataResponse_element();
        new MetadataService.DeployMessage();
        new MetadataService.FlowSubflowInputAssignment();
        new MetadataService.ReportColumn();
        new MetadataService.ReportType();
        new MetadataService.CodeCoverageResult();
        new MetadataService.NetworkAccess();
        new MetadataService.RecordTypePicklistValue();
        new MetadataService.describeMetadata_element();
        new MetadataService.ReportParam();
        new MetadataService.RoleOrTerritory();
        new MetadataService.FlowStep();
        new MetadataService.FlowApexPluginCallInputParameter();
        new MetadataService.Role();
        new MetadataService.RetrieveResult();
        new MetadataService.DescribeMetadataObject();
        new MetadataService.DashboardFilterOption();
        new MetadataService.LayoutColumn();
        new MetadataService.RunTestSuccess();
        new MetadataService.ListViewFilter();
        new MetadataService.CustomField();
        new MetadataService.deployResponse_element();
        new MetadataService.DataCategory();
        new MetadataService.FlowOutputFieldAssignment();
        new MetadataService.EmailTemplate();
        new MetadataService.ObjectUsage();
        new MetadataService.FileProperties();
        new MetadataService.BusinessProcess();
        new MetadataService.ReportCrossFilter();
        new MetadataService.FlowSubflowOutputAssignment();
        new MetadataService.ListView();
        new MetadataService.AsyncResult();
        new MetadataService.ArticleTypeChannelDisplay();
        new MetadataService.checkRetrieveStatus_element();
        new MetadataService.FlowTextTemplate();
        new MetadataService.RelatedListItem();
        new MetadataService.FlowNode();
        new MetadataService.ListMetadataQuery();
        new MetadataService.FlowConnector();
		new MetadataService.FlowRecordLookup();
        new MetadataService.DebuggingHeader_element();
        new MetadataService.CustomDataTypeComponentTranslation();
        new MetadataService.FlowDecision();
        new MetadataService.IpRange();
        new MetadataService.FlowApexPluginCallOutputParameter();
        new MetadataService.CustomLabel();
        new MetadataService.Attachment();
        new MetadataService.CustomConsoleComponents();
        new MetadataService.RunTestFailure();
        new MetadataService.Territory();
        new MetadataService.SharedTo();
        new MetadataService.FlowRecordFilter();
        new MetadataService.SubtabComponents();
        new MetadataService.Picklist();
        new MetadataService.ReportLayoutSection();
        new MetadataService.SummaryLayoutItem();
        new MetadataService.LayoutSection();
        new MetadataService.ReportTimeFrameFilter();
        new MetadataService.LayoutSectionTranslation();
        new MetadataService.listMetadata_element();
        new MetadataService.ValidationRule();
        new MetadataService.WorkspaceMapping();
        new MetadataService.MetadataWithContent();
        new MetadataService.ValidationRuleTranslation();
        new MetadataService.Metadata();
        new MetadataService.FlowSubflow();
        new MetadataService.FlowScreenField();
        new MetadataService.SiteWebAddress();
        new MetadataService.RetrieveMessage();
        new MetadataService.SessionHeader_element();
        new MetadataService.SummaryLayout();
        new MetadataService.FlowCondition();
        new MetadataService.DeployOptions();
        new MetadataService.FlowAssignment();
        new MetadataService.FlowElementReferenceOrValue();
        new MetadataService.ActionOverride();
        new MetadataService.WorkflowAction();
        new MetadataService.LayoutTranslation();
        new MetadataService.ApexTrigger();
        new MetadataService.FlowAssignmentItem();
        new MetadataService.CustomLabels();
        new MetadataService.PackageTypeMembers();
        new MetadataService.PicklistValue();
        new MetadataService.RemoteSiteSetting();
        new MetadataService.deploy_element();
        new MetadataService.retrieveResponse_element();
        new MetadataService.ArticleTypeTemplate();
        new MetadataService.ReportGrouping();
        new MetadataService.SharingRecalculation();
        new MetadataService.WebLinkTranslation();
        new MetadataService.ObjectRelationship();
        new MetadataService.ListPlacement();
        new MetadataService.SiteRedirectMapping();
        new MetadataService.LetterheadLine();
        new MetadataService.CustomTab();
        new MetadataService.FlowChoiceUserInput();
        new MetadataService.Letterhead();
        new MetadataService.FlowConstant();
        new MetadataService.PackageVersion();
        new MetadataService.checkRetrieveStatusResponse_element();
        new MetadataService.SharingReason();
        new MetadataService.RunTestsResult();
        new MetadataService.MiniLayout();
        new MetadataService.FlowVariable();
        new MetadataService.DashboardFilter();
        new MetadataService.CodeLocation();
        new MetadataService.ReportFilterItem();
        new MetadataService.FlowDynamicChoiceSet();
        new MetadataService.CustomDataTypeComponent();
        new MetadataService.ApexClass();
        new MetadataService.DebuggingInfo_element();
        new MetadataService.SessionSettings();
        new MetadataService.Document();
        new MetadataService.DeployResult();
        new MetadataService.LayoutItem();
        new MetadataService.SharingReasonTranslation();
        new MetadataService.checkDeployStatusResponse_element();
        new MetadataService.ReportColorRange();
        new MetadataService.SearchLayouts();
        new MetadataService.LetterheadHeaderFooter();
        new MetadataService.KnowledgeAnswerSettings();
        new MetadataService.ExternalDataSource();
        new MetadataService.Country();
        new MetadataService.ReputationLevels();
        new MetadataService.KnowledgeSitesSettings();
        new MetadataService.AddressSettings();
        new MetadataService.AuthProvider();
        new MetadataService.EscalationAction();
        new MetadataService.State();
        new MetadataService.AssignmentRule();
        new MetadataService.CountriesAndStates();
        new MetadataService.AssignmentRules();
        new MetadataService.KnowledgeCaseSettings();
        new MetadataService.ChatterAnswersReputationLevel();
        new MetadataService.Community();
        new MetadataService.RuleEntry();
        new MetadataService.ApexPage();
        new MetadataService.StaticResource();
        new MetadataService.FiscalYearSettings();
        new MetadataService.CompanySettings();
        new MetadataService.WebToCaseSettings();
        new MetadataService.FieldOverride();
        new MetadataService.QuotasSettings();
        new MetadataService.Skill();
        new MetadataService.AgentConfigProfileAssignments();
        new MetadataService.SkillAssignments();
        new MetadataService.LiveAgentConfig();
        new MetadataService.ApprovalPageField();
        new MetadataService.QuickActionList();
        new MetadataService.InstalledPackage();
        new MetadataService.PushNotification();
        new MetadataService.LiveChatAgentConfig();
		new MetadataService.AdjustmentsSettings();                                 
		new MetadataService.QuickActionListItem();                       
		new MetadataService.OpportunityListFieldsSelectedSettings();        
		new MetadataService.ApprovalStepRejectBehavior();
		new MetadataService.ApprovalEntryCriteria();           
		new MetadataService.ApprovalStepApprover();                                
		new MetadataService.QuoteSettings();                                  
		new MetadataService.Network();
		new MetadataService.LiveChatDeploymentDomainWhitelist();
		new MetadataService.Approver();
		new MetadataService.SamlSsoConfig();
		new MetadataService.ApprovalSubmitter();
		new MetadataService.KeyboardShortcuts();
		new MetadataService.AgentConfigAssignments();
		new MetadataService.DefaultShortcut();
		new MetadataService.SkillUserAssignments();
		new MetadataService.NextAutomatedApprover();
		new MetadataService.ForecastRangeSettings();
		new MetadataService.IdeaReputationLevel();
		new MetadataService.NetworkTabSet();
		new MetadataService.SkillProfileAssignments();
		new MetadataService.CustomShortcut();
		new MetadataService.AgentConfigUserAssignments();
		new MetadataService.NetworkMemberGroup();
		new MetadataService.QuickActionTranslation();		
        new MetadataService.ConnectedAppOauthConfig();
        new MetadataService.FlowLoop();
        new MetadataService.renameMetadata_element();
        new MetadataService.FeedLayout();
        new MetadataService.AppMenuItem();
        new MetadataService.ReportChartComponentLayoutItem();
        new MetadataService.AppMenu();
        new MetadataService.ConnectedAppIpRange();
        new MetadataService.Error();
        new MetadataService.ComponentInstanceProperty();
        new MetadataService.RelatedContent();
        new MetadataService.SupervisorAgentConfigSkills();
        new MetadataService.ComponentInstance();
        new MetadataService.SidebarComponent();
        new MetadataService.SaveResult();
        new MetadataService.readMetadataResponse_element();
        new MetadataService.FlexiPageRegion();
        new MetadataService.deleteMetadata_element();
        new MetadataService.ConnectedAppMobileDetailConfig();
        new MetadataService.AccountSettings();
        new MetadataService.OrderSettings();
        new MetadataService.LookupFilterTranslation();
        new MetadataService.createMetadataResponse_element();
        new MetadataService.updateMetadata_element();
        new MetadataService.LookupFilter();
        new MetadataService.updateMetadataResponse_element();
        new MetadataService.FlexiPage();
        new MetadataService.createMetadata_element();
        new MetadataService.FeedLayoutComponent();
        new MetadataService.RelatedContentItem();
        new MetadataService.readMetadata_element();
        new MetadataService.NameSettings();
        new MetadataService.ReputationPointsRules();
        new MetadataService.FlowMetadataValue();
        new MetadataService.CustomMetadataValue();
        new MetadataService.HistoryRetentionPolicy();
        new MetadataService.UpsertResult();
        new MetaDataService.Territory2RuleAssociation();
        new MetaDataService.XOrgHub();
        new MetadataService.Territory2RuleItem();
        new MetadataService.DataPipeline();
        new MetadataService.UiPlugin();
        new MetadataService.Territory2Rule();
        new MetaDataService.XOrgHubSharedObject();
        new MetadataService.Territory2Type();
        new MetadataService.StandardFieldTranslation();
        new MetadataService.Territory2Model();
        new MetadataService.PersonListSettings();
        new MetadataService.ChannelLayoutItem();
        new MetadataService.Territory2Settings();
        new MetadataService.FieldValue();
        new MetadataService.ChannelLayout();
        new MetadataService.CustomPermissionDependencyRequired();
        new MetadataService.ReputationBranding();
        new MetadataService.FeedItemSettings();
        new MetadataService.FlowBaseElement();
        new MetadataService.Territory2();        
        new MetaDataService.deployRecentValidationResponse_element();
        new MetaDataService.MatchingRule();
        new MetaDataService.describeValueType_element();
        new MetaDataService.MatchingRuleItem();
        new MetaDataService.MarketingResourceType();
        new MetaDataService.MatchingRules();
        new MetaDataService.PersonalJourneySettings();
        new MetaDataService.AccountSharingRuleSettings();
        new MetaDataService.NamedCredential();
        new MetaDataService.DescribeValueTypeResult();
        new MetaDataService.PicklistEntry();
        new MetaDataService.ValueTypeField();
        new MetaDataService.AllOrNoneHeader_element();
        new MetaDataService.Territory2SettingsOpportunityFilter();
        new MetaDataService.PathAssistantStep();
        new MetaDataService.PlatformActionList();
        new MetaDataService.PathAssistant();
        new MetaDataService.PlatformCachePartition();
        new MetaDataService.TransactionSecurityAction();
        new MetaDataService.PlatformActionListItem();
        new MetaDataService.PlatformCachePartitionType();
        new MetaDataService.TransactionSecurityPolicy();
        new MetaDataService.KnowledgeCommunitiesSettings();
        new MetaDataService.PathAssistantSettings();
        new MetaDataService.AnalyticsCloudComponentLayoutItem();
        new MetaDataService.LeadConvertSettings();
        new MetaDataService.LiveChatSensitiveDataRule();
        new MetaDataService.TransactionSecurityNotification();
        new MetadataService.DelegateGroup();
        new MetadataService.EventType();
        new MetadataService.ModerationRule();
        new MetadataService.WaveDashboard();
        new MetaDataService.OrgPreferenceSettings();
        new MetadataService.GlobalPicklistValue();
        new MetadataService.PicklistValue();
        new MetadataService.KeywordList();
        new MetadataService.GlobalValueSet();
        new MetadataService.OrganizationSettingsDetail();
        new MetadataService.DuplicateRuleFilterItem();
        new MetadataService.ContentAsset();
        new MetadataService.EmbeddedServiceConfig();
        new MetadataService.DuplicateRule();
        new MetadataService.ValueSetValuesDefinition();
        new MetadataService.Keyword();
        new MetadataService.OpportunityListFieldsLabelMapping();
        new MetadataService.NavigationMenuItem();
        new MetadataService.DuplicateRuleFilter();
        new MetadataService.EventTypeParameter();
        new MetadataService.DuplicateRuleMatchRule();
        new MetadataService.ObjectMappingField();
        new MetadataService.ValueSet();
        new MetadataService.ContentAssetRelationships();
        new MetadataService.ContentAssetVersions();
        new MetadataService.ExternalServiceRegistration();
        new MetadataService.KnowledgeCaseField();
        new MetadataService.ContentAssetVersion();
        new MetadataService.ModeratedEntityField();
        new MetadataService.ObjectMapping();
        new MetadataService.TabLimitConfig();
        new MetadataService.ValueTranslation();
        new MetadataService.StandardValueSet();
        new MetadataService.NavigationLinkSet();
        new MetadataService.StandardValueSetTranslation();
        new MetadataService.OpportunityListFieldsUnselectedSettings();
        new MetadataService.GlobalValueSetTranslation();
        new MetadataService.StandardValue();
        new MetadataService.ContentAssetLink();
        new MetadataService.ValueSettings();
        Test.stopTest();
    }

}
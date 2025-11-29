// ccEmailController.js
({
    init: function(cmp) {
        cmp.set('v.selectedMembers', []);
    },

    messagePersonalizationReady: function(cmp, event) {
        var selectedMembers = event.getParam('arguments').members || [];
        cmp.set('v.selectedMembers', selectedMembers);

        if (selectedMembers.length) {
            var data = selectedMembers[0].customData || {};
            cmp.set('v.ccEmail', data.ccEmail || '');
        }
        var spinner = cmp.find('mySpinner');
        $A.util.addClass(spinner, 'slds-hide');
    },

    handleInputChanged: function(cmp) {
        var data = { ccEmail: cmp.get('v.ccEmail') };

        var selectedMembers = cmp.get('v.selectedMembers');
        var id, dataProvidedEvent;

        selectedMembers.forEach(function(member) {
            dataProvidedEvent = $A.get('e.mcdm_15:JourneyApprovalsDataProvided');
            id = member.campaignMemberId || member.objectId;
            dataProvidedEvent.setParams({
                id: id,
                data: data
            });
            dataProvidedEvent.fire();
        });
    }
})
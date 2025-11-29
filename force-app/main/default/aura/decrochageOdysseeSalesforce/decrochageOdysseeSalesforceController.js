({
	invoke :  function(component, event, helper) {
        try {
            let address = component.get("v.url2");
            let urlEvent = $A.get("e.force:navigateToURL");
            urlEvent.setParams({"url": address});
            urlEvent.fire();
            
            console.log(event)
            if (urlEvent) {
                let timeout = setTimeout(() => {
                    window.location.reload();
                    clearTimeout(timeout);
                }, 500);
            }
        } catch (error) {
            console.error(error)
        }
    }


})
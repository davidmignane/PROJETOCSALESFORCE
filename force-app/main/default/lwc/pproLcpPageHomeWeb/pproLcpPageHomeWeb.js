import { track,wire } from 'lwc';
import { LightningElement } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { loadStyle } from 'lightning/platformResourceLoader';
import LogoFoyer from '@salesforce/resourceUrl/profilePME'; 
import SuezLogo from '@salesforce/resourceUrl/suezLogo';
import SuezLogoLight from '@salesforce/resourceUrl/suezLogoLight';
import OdiveaLogo from '@salesforce/resourceUrl/odiveaLogo';
import OdiveaLogoLight from '@salesforce/resourceUrl/odiveaLogoLight';
import FaviconSuez  from '@salesforce/resourceUrl/suez_tabIcon';
import ButtonAccordion from '@salesforce/resourceUrl/buttonAccordion'; 
import buttonAccordionMoins from '@salesforce/resourceUrl/buttonAccordionMoins';
import SuezPictos1 from '@salesforce/resourceUrl/SuezPick1';
import SuezPictos2 from '@salesforce/resourceUrl/SuezPictos2';
import SuezPictos3 from '@salesforce/resourceUrl/SuezPictos3';
import suezPictosTop from '@salesforce/resourceUrl/suezPictosTop';
import switchPictosTop from '@salesforce/resourceUrl/switchPictosTop';
import fluidsPictosTop from '@salesforce/resourceUrl/fluidsPictosTop';
import pictoUser from '@salesforce/resourceUrl/pictoUser';
import VectorLogo from '@salesforce/resourceUrl/Vector';

/*test */
import SuezWaterHeader from '@salesforce/resourceUrl/SuezWaterHeader';
import SuezWaterHeaderMobile from '@salesforce/resourceUrl/heroDataMobileHeader';
import SwitchHeaderMobile from '@salesforce/resourceUrl/heroSwitchMobileHeader';
import FluidsHeaderMobile from '@salesforce/resourceUrl/heroFluidsMobileHeader';
import SuezWaterCard from '@salesforce/resourceUrl/SuezWaterCard0';
import SwitchCard0 from '@salesforce/resourceUrl/switchCard0';
import FluidsCard0 from '@salesforce/resourceUrl/FluidsCard0';

/*test*/
import SwitchHeader from '@salesforce/resourceUrl/SwitchHeader';
import FluidsHeader from '@salesforce/resourceUrl/FluidsHeader';
import SuezWaterCard1 from '@salesforce/resourceUrl/SuezWaterCard1';
import SuezWaterCard2 from '@salesforce/resourceUrl/SuezWaterCard2';
import SuezWaterCard3 from '@salesforce/resourceUrl/SuezWaterCard3';
import FluidsCard1 from '@salesforce/resourceUrl/FluidsCard1';
import switchCard1Top from '@salesforce/resourceUrl/switchCard1Top';
import switchCard2Top from '@salesforce/resourceUrl/switchCard2Top';
import switchCard3Top from '@salesforce/resourceUrl/switchCard3Top';
import switchCard4Top from '@salesforce/resourceUrl/switchCard4Top';
import IconTelechargementBro from '@salesforce/resourceUrl/IconTelechargementBro';
import iconContacterNous from '@salesforce/resourceUrl/iconContacterNous';
import IconTelechargementBroNoir from '@salesforce/resourceUrl/IconTelechargementBroNoir';
import iconContacterNousNoir from '@salesforce/resourceUrl/iconContacterNousNoir';
import CardProfileGestionnaire from '@salesforce/resourceUrl/CardProfileGestionnaire';
import CardProfileEntreprise from '@salesforce/resourceUrl/CardProfileEntreprise';
import CardProfileCollectivites from '@salesforce/resourceUrl/CardProfileCollectivites';
import CardProfilePME from '@salesforce/resourceUrl/CardProfilePME';
import switchCard1Actu from '@salesforce/resourceUrl/switchCard1Actu';
import switchCard2Actu from '@salesforce/resourceUrl/switchCard2Actu';
import BonSavoirIcon from '@salesforce/resourceUrl/BonSavoirIcon';
import DownloadBottom from '@salesforce/resourceUrl/DownloadBottom';
import EnvelopeIcon from '@salesforce/resourceUrl/EnvelopeIcon';
import IconCrossMenu from '@salesforce/resourceUrl/crossIcon';
import IconburgerMenu from '@salesforce/resourceUrl/burgerIcon';
import IconArraw from '@salesforce/resourceUrl/IconArraw';
import SUEZ_RESSOURCES from '@salesforce/resourceUrl/PPRO_Suez_Assets';
import ArrowRight from '@salesforce/resourceUrl/ArrowRight';


//video 
import montageMp4 from '@salesforce/resourceUrl/Montage';

//pdf
import SwdtPDF from '@salesforce/resourceUrl/SwdtPDF';
import FluidsPDF from '@salesforce/resourceUrl/FluidsPDF';
import SwitchPDF from '@salesforce/resourceUrl/SwitchPDF';

import dinProFont from '@salesforce/resourceUrl/dinProFont';

import SuezPictos1x from '@salesforce/resourceUrl/SuezPick1x';
import SuezPictos2x from '@salesforce/resourceUrl/SuezPick2x';
import SuezPictos3x from '@salesforce/resourceUrl/SuezPick3x';

import SwitchPictos1x from '@salesforce/resourceUrl/SwitchPick1x';
import SwitchPictos2x from '@salesforce/resourceUrl/SwitchPick2x';
import SwitchPictos3x from '@salesforce/resourceUrl/SwitchPick3x';

import FluidsPictos1x from '@salesforce/resourceUrl/FluidsPictos1x';
import FluidsPictos2x from '@salesforce/resourceUrl/FluidsPictos2x';
import FluidsPictos3x from '@salesforce/resourceUrl/FluidsPictos3x';

import { canShowExtraButtons } from 'c/pproUtility';

export default class pproLcpPageHomeWeb extends LightningElement {
    isMobile = false;
    isLoading = false;
    referrerDomain = 'Inconnu';
    imageUrl = LogoFoyer;
    LogoSuez =  SuezLogo;
    LogoSuezLight =  SuezLogoLight;
    FaviconSuez = FaviconSuez;
    ButtonAccordion = ButtonAccordion;
    buttonAccordionMoins = buttonAccordionMoins;
    SuezPictos1 = SuezPictos1;
    suezSrc1Set = `${SuezPictos1x} 1x, ${SuezPictos2x} 2x, ${SuezPictos3x} 3x`;
    SuezPictos2 = SuezPictos2;
    suezSrc2Set = `${SwitchPictos1x} 1x, ${SwitchPictos2x} 2x, ${SwitchPictos3x} 3x`;
    SuezPictos3 = SuezPictos3;
    suezSrc3Set = `${FluidsPictos1x} 1x, ${FluidsPictos2x} 2x, ${FluidsPictos3x} 3x`;
    suezPictosTop = suezPictosTop;
    switchPictosTop = switchPictosTop;
    fluidsPictosTop = fluidsPictosTop;
    pictoUser = pictoUser;
    VectorLogo = VectorLogo;
    SuezWaterCard1 = SuezWaterCard1;
    SuezWaterCard2 = SuezWaterCard2;
    SuezWaterCard3 = SuezWaterCard3;
    FluidsCard1 = FluidsCard1;
    switchCard1Top = switchCard1Top;
    switchCard2Top = switchCard2Top;
    switchCard3Top = switchCard3Top;
    switchCard4Top = switchCard4Top;
    iconContacterNous = iconContacterNous;
    IconTelechargementBro = IconTelechargementBro;
    iconContacterNousNoir = iconContacterNousNoir;
    IconTelechargementBroNoir = IconTelechargementBroNoir;
    CardProfilePME = CardProfilePME;
    CardProfileCollectivites = CardProfileCollectivites;
    CardProfileEntreprise = CardProfileEntreprise;
    CardProfileGestionnaire = CardProfileGestionnaire;
    switchCard1Actu = switchCard1Actu;
    switchCard2Actu = switchCard2Actu;
    BonSavoirIcon = BonSavoirIcon;
    montageMp4 = montageMp4;
    IconArraw = IconArraw;
    
    DownloadBottom = DownloadBottom;
    EnvelopeIcon = EnvelopeIcon;
    IconCrossMenu = IconCrossMenu;
    IconburgerMenu = IconburgerMenu;
    IframeBarHeader = SUEZ_RESSOURCES + "/Frame_31.png";
    ArrowRight = ArrowRight;

    isMobile = window.matchMedia('(max-width: 768px)').matches;

    //backgroundStyle = 'background-image: url(${imageUrl});';
    backgroundStyle = `background-image: url(${LogoFoyer}); background-size: cover; background-repeat: no-repeat; background-position: center; height:396px;width:328px;`;
    backgroundStyle2 = `background-image: url(${LogoFoyer}); background-size: cover; background-repeat: no-repeat; background-position: center; height:512px;width:100%;`;
    SuezWaterHeader = `background-image: url(${SuezWaterHeader}); background-size: cover; background-repeat: no-repeat; background-position: center;`;
    SuezWaterHeaderMobile = `background-image: url(${SuezWaterHeaderMobile}),linear-gradient(180deg, rgba(3, 15, 64, 0) 18.61%, #030F40 80.47%); background-size: 100% 50% cover; background-repeat: no-repeat; background-position: top center;`;
    SwitchHeader = `background-image: url(${SwitchHeader}); background-size: cover; background-repeat: no-repeat; background-position: center;`;
    SwitchHeaderMobile = `background-image: url(${SwitchHeaderMobile}),linear-gradient(180deg, rgba(3, 15, 64, 0) 0%, #030F40 100%); background-size: 100% 50% cover; background-repeat: no-repeat; background-position: top center;`;
    FluidsHeader = `background-image: url(${FluidsHeader}); background-size: cover; background-repeat: no-repeat; background-position: center;`;
    FluidsHeaderMobile = `background-image: url(${FluidsHeaderMobile}),linear-gradient(180deg, rgba(3, 15, 64, 0) 0%, #030F40 100%); background-size: 100% 50% cover; background-repeat: no-repeat; background-position: top center;`;
    SuezWaterService = `background-image: url(${SuezWaterHeader}); background-size: cover; background-repeat: no-repeat; background-position: 70% center;height:396px;width:328px;`;
    SuezWaterCard0 = `background-image: url(${SuezWaterCard}); background-size: cover; background-repeat: no-repeat; background-position: 70% center;`;
    SwitchCard0 = `background-image: url(${SwitchCard0}); background-size: cover; background-repeat: no-repeat; background-position: 70% center;`;
    FluidsCard0 = `background-image: url(${FluidsCard0}); background-size: cover; background-repeat: no-repeat; background-position: 70% center;`;
    
    SwitchHeaderService = `background-image: url(${SwitchHeader}); background-size: cover; background-repeat: no-repeat; background-position: 93% center;height:396px;width:328px;`;
    FluidsHeaderService = `background-image: url(${FluidsHeader}); background-size: cover; background-repeat: no-repeat; background-position: 92% center;height:396px;width:328px;overflow:hidden`;


    /* service-card-img */
    /*heroFluidsMobileHeader
    heroDataMobileHeader*/

    /*background-image: url(/portailproweb/webruntime/org-asset/4bc248f327/resource/081G50000016T6n); background-size: 100% 50%; background-repeat: no-repeat; background-position: top center;*/



    imgCollectivites = 'https://example.com/collectivites.jpg';
    imgGrandesEntreprises = 'https://example.com/grandes-entreprises.jpg';
    imgLogements = 'https://example.com/logements.jpg';
    imgPME = 'https://example.com/pme.jpg';

    //lien vers portail particuliers
    lien_particuliers_suez='https://www.toutsurmoneau.fr';
    lien_particuliers_odivea=' https://www.odivea.fr/';
    @track lien_particuliers=this.lien_particuliers_suez;
    @track agnecy='Suez';

    @track isConnect = false;
    @track isPrincipal = true;
    @track isConnectFuids = false;
    @track isSuezWater = false;
    @track isAllChild = false;
    @track isAllConnect = false;
    @track isWaterAndConnectFluids = false;

    @track isOpenToggle = false;
    @track startUrl;
    @track servicesFiltered;
    @track servicesFilteredHeader
    @track subsectionFilteredTwoWaterData;
    @track subsectionFilteredWaterData;
    @track iconMenuReplaceCross =  false;
    @track cardDataId = 0;
    @track faqItems = [
        {
            id: 1,
            question: 'Comment inviter des collaborateurs ?',
            answer: 'Pour inviter des collaborateurs, allez dans votre espace pro, section "Utilisateurs", puis cliquez sur "Ajouter un collaborateur".',
            isOpen: false,
            icon: 'utility:add'
        },
        {
            id: 2,
            question: 'Comment rattacher mes contrats/compteurs ?',
            answer: 'Pour rattacher vos contrats, connectez-vous à votre espace pro, puis allez dans "Mes contrats" et suivez les instructions.',
            isOpen: false,
            icon: 'utility:add'
        },
        {
            id: 3,
            question: 'Comment créer mon compte en ligne ?',
            answer: 'Pour créer votre Espace pro, cliquez sur "Espace client" (en haut à droite), puis sur "Accéder à mon espace pro". Ensuite, allez dans "Je crée mon compte", renseignez vos informations personnelles et votre référence client, et confirmez votre identité. Votre Espace pro est créé, félicitations !',
            isOpen: false,
            icon: 'utility:add'
        }
    ];

    @track services = [
        {
            id: 1,
            name: 'SUEZ Water Data Transfer',
            desciption: 'Récupérez toutes les données de consommation d’eau de vos bâtiments',
            headerH1: 'Facilitez votre suivi d’alimentation et facturation en eau',
            descriptionHeader: 'Grâce à la solution SUEZ Water Data Transfer vous pouvez recevoir automatiquement vos données par API (Interface de Programmation d’Application).',
            icon: this.suezPictosTop,
            icon2:this.SuezPictos1,
            srcset: this.suezSrc1Set,
            backgroundStyleheader: this.SuezWaterHeader,
            backgroundStyleheaderMobile: this.SuezWaterHeaderMobile,    
            backgroundStyle: this.SuezWaterCard0
        },
        {
            id: 2,
            name: 'ON’Connect™ Switch',
            desciption: 'Pilotez à distance l’alimentation en eau de vos bâtiments en temps réel',
            headerH1: 'Pilotez à distance l’alimentation en eau de vos bâtiments en temps réel',
            descriptionHeader: 'Grâce à ON’connect switch, gagnez en sécurité et en flexibilité en profitant de la coupure automatique en cas de fuites à distance ainsi que la programmation des ouvertures et fermetures.',
            icon: this.switchPictosTop,
            icon2:this.SuezPictos2,
            srcset: this.suezSrc2Set,
            backgroundStyleheader: this.SwitchHeader,
            backgroundStyleheaderMobile: this.SwitchHeaderMobile,  
            backgroundStyle: this.SwitchCard0
        },
        {
            id: 3,
            name: 'ON’Connect™ Fluids',
            desciption: 'Suivez vos consommations d’eau et d’énergie dans un portail unique',
            headerH1: 'Améliorez la performance environnementale de vos bâtiments',
            descriptionHeader: 'Grâce à ON’Connect Fluids, centralisez toutes vos données utiles à l’analyse de vos consommations en eau, électricité, gaz et énergie des bâtiments suivis, et construisez un plan d’action efficace pour votre transition énergétique via une plateforme numérique',
            icon: this.fluidsPictosTop,
            icon2:this.SuezPictos3,
            srcset: this.suezSrc3Set,
            backgroundStyleheader: this.FluidsHeader,
            backgroundStyleheaderMobile: this.FluidsHeaderMobile,  
            backgroundStyle: this.FluidsCard0
        },
    ];
    @track subsectionWaterData = [
        /* water*/
        {
            id: 1,
            type: 1,
            name: 'Préservez l’eau',
            desciption: [
                {
                    descriptionValue : 'Réduction des pertes en eau'
                },
                {
                    descriptionValue : 'Réduction de l’empreinte environnementale'
                },
                {
                    descriptionValue : 'Permet de respecter le décret tertiaire'
                },
                {
                    descriptionValue : 'Met en avant le positionnement éco-responsable de votre entreprise'
                }
            ],
            backgroundStyle : this.SuezWaterCard1
        },
        {
            id: 2,
            type: 1,
            name: 'Maitrisez votre budget',
            desciption: [
                {
                    descriptionValue : 'Identifie les économies réalisables & élaboration d’un plan d’actions'
                },
                {
                    descriptionValue : 'Facilite la gestion de vos factures'
                }
            ],
            backgroundStyle : this.SuezWaterCard2
        },
        {
            id: 3,
            type: 1,
            name: 'Optimisez la gestion de votre eau',
            desciption: [
                {
                    descriptionValue : 'Gain de temps grâce à la collecte automatique des données de vos compteur télérelevés'
                },
                {
                    descriptionValue : 'Analyse plus simple des consommations '
                },
                {
                    descriptionValue : 'Intervention plus rapide en cas de fuite afin d’éviter les pannes coûteuses'
                }
            ],
            backgroundStyle : this.SuezWaterCard3
        },
        /* Switch*/
        {
            id: 1,
            type: 2,
            name: 'Pilotez votre consommation',
            desciption: [
                {
                    descriptionValue : 'Équipement des points d’alimentation en eau sur votre partie privative'
                },
                {
                    descriptionValue : 'Suivi et pilotage centralisé via un portail web'
                },
                {
                    descriptionValue : 'Sectorisation de votre site pour un meilleur suivi'
                }
            ],
            backgroundStyle : this.switchCard1Top
        },
        {
            id: 2,
            type: 2,
            name: 'Adaptez et suivez votre rythme',
            desciption: [
                {
                    descriptionValue : 'Programmation d’horaires de coupure automatique (nuits, week end, congés, vacances scolaires...)'
                }
            ],
            backgroundStyle : this.switchCard2Top
        },
        {
            id: 3,
            type: 2,
            name: 'Anticipez et maîtrisez les risques',
            desciption: [
                {
                    descriptionValue : 'Ouverture/fermeture à distance'
                },
                {
                    descriptionValue : 'Coupure automatisée en cas de fuite avérée'
                },
                {
                    descriptionValue : 'Restez serein(e)s'
                }
            ],
            backgroundStyle : this.switchCard3Top
        },
        {
            id: 4,
            type: 2,
            name: 'Soyez alerté en temps réel',
            desciption: [
                {
                    descriptionValue : 'Alarmes et envoi d’alertes (sms, mail, notifications) dès détection d’un dépassement de consommation'
                },
                {
                    descriptionValue : 'Paramétrage de seuils d’alertes pour une sécurité maximale'
                }
            ],
            backgroundStyle : this.switchCard4Top
        },
        /* fluids*/
        {
            id: 1,
            type: 3,
            name: 'Suivez précisément vos données ',
            desciption: [
                {
                    descriptionValue : 'Cartographie dynamique'
                },
                {
                    descriptionValue : 'Tableaux de bord d’analyse multi fluide'
                },
                {
                    descriptionValue : 'Suivi de la performance énergétique'
                }
            ],
            backgroundStyle : this.FluidsCard1
        },
        {
            id: 2,
            type: 3,
            name: 'Trackez les fuites',
            desciption: [
                {
                    descriptionValue : 'Alertes fuites d’eau avec différents niveaux'
                }
            ],
            backgroundStyle : this.SuezWaterCard2
        },
        {
            id: 3,
            type: 3,
            name: '(Rapports de performance)',
            desciption: [
                {
                    descriptionValue : 'Edition de rapports pour mesurer la performance des actions engagées'
                },
                {
                    descriptionValue : 'Construire sa trajectoire énergétique'
                },
                {
                    descriptionValue : 'Suivi d’avancement des objectifs'
                }
            ],
            backgroundStyle : this.SuezWaterCard3
        }
    ]

    @track showExtraButtons = false;
    connectedCallback(){
       
        canShowExtraButtons().then(result => {
            this.showExtraButtons = result;
            console.log('AJR thi.showExtraButtons', this.showExtraButtons);
        });
        try{
            /*const fromClick = localStorage.getItem('fromClick');
            if(fromClick == '1'){
                this.cardDataId = '1'
                this.servicesFiltered = this.services.filter(service=>service.id !==1);
                this.servicesFilteredHeader = this.services.filter(service=>service.id ==1);
                const subsectionFilteredInit = this.subsectionWaterData.filter(service=>service.type ==1);
                this.subsectionFilteredWaterData = subsectionFilteredInit.filter(service=>service.id !==3);
                this.subsectionFilteredTwoWaterData = subsectionFilteredInit.filter(service=>service.id ==3);
                this.isConnect = false;
                this.isPrincipal = false;
                this.isSuezWater = true;
                this.isAllChild = true;
                this.isAllConnect = false;
                this.isConnectFuids = false;
                this.isWaterAndConnectFluids = true;
                window.scrollTo(0, 0);
            }
            else if(fromClick == '2'){
                this.cardDataId = '2'
                this.isConnect = true;
                this.isPrincipal = false;
                this.isConnectFuids = false;
                this.isSuezWater = false;
                this.isAllChild = true;
                this.isAllConnect = true;
                this.isWaterAndConnectFluids = false;
                this.servicesFiltered = this.services.filter(service=>service.id !==2);
                this.servicesFilteredHeader = this.services.filter(service=>service.id ==2);
                this.subsectionFilteredWaterData = this.subsectionWaterData.filter(service=>service.type ==2);
                window.scrollTo(0, 0);
            } else if(fromClick == '3'){
                this.cardDataId = '3'
                this.isConnect = false;
                this.isPrincipal = false;
                this.isConnectFuids = true;
                this.isSuezWater = false;
                this.isAllChild = true;
                this.isAllConnect = true;
                this.isWaterAndConnectFluids = true;
                this.servicesFiltered = this.services.filter(service=>service.id !==3);
                this.servicesFilteredHeader = this.services.filter(service=>service.id ==3);
                const subsectionFilteredInit = this.subsectionWaterData.filter(service=>service.type ==3);
                this.subsectionFilteredWaterData = subsectionFilteredInit.filter(service=>service.id !==3);
                this.subsectionFilteredTwoWaterData = subsectionFilteredInit.filter(service=>service.id ==3);
                window.scrollTo(0, 0);
            }*/
            console.log('lien particuliers:', this.lien_particuliers);
            document.title = 'SUEZ | Entreprises & Administrations';
            // const referrer =  document.referrer;

            // requestAnimationFrame(() => {
            //     const container2 =  this.template.querySelector('.container2');
            //     const subsection2 =  this.template.querySelector('.suez-subsection2'); 
            //     const brochures =  this.template.querySelector('.brochures');
            //     const services =  this.template.querySelector('.services');
            //     if(container2){
            //         container2.style.display = 'none';
            //     }
            //     if(subsection2){
            //         subsection2.style.display = 'none';
            //     }
            //     if(brochures){
            //         brochures.style.display = 'none';
            //     }
            //     if(services){
            //         services.style.display = 'none';
            //     }
            // });
            
            
            // if(referrer) {
            //     const url = new URL(referrer);
            //     this.referrerDomain = URL.hosname;
            //     console.log('erreur lors de recu',this.referrerDomain);
            // }


            //set brand:
            const currentUrl = window.location.href;
            console.log('Current URL:', currentUrl);
            console.log('Lowercase URL:', currentUrl.toLowerCase());
            console.log('Contains "odivea"?', currentUrl.toLowerCase().includes('odivea'));
            console.log("odivea?"+currentUrl.includes('Odivea'))
            if (currentUrl.toLowerCase().includes('odivea')) {
                this.agnecy='Odivea';
                document.title = 'ODIVEA | Entreprises & Administrations';
                console.log('odivea logo sr link:',OdiveaLogo);
                this.LogoSuez =  OdiveaLogo;
                this.LogoSuezLight =  OdiveaLogoLight;
                this.lien_particuliers=this.lien_particuliers_odivea;
                // this.updateFavicon(this.FaviconSuez );
            }
            else{
                this.updateFavicon(this.FaviconSuez );
            }
            console.log('lien particuliers:', this.lien_particuliers);


        } catch(error) {
            console.log('erreur lors de recu',error);
        }
    }
    renderedOnce = false;

    renderedCallback() {
       // window.scrollTo({ top: 0, behavior: 'smooth' });
        if (this.renderedOnce) return;
        this.renderedOnce = true;
        localStorage.setItem('fromClick','0');
        const logoHeaderElement = this.template.querySelector('[data-id="logo-header"]');
        /*if(this.isPrincipal){
            const HeaderElement = this.template.querySelector('[data-id="container"]');
                if(HeaderElement){
                    HeaderElement.scrollIntoView({behavior: 'smooth'});

                }
        }*/
        
        console.log("logo-header"+logoHeaderElement);
        if (logoHeaderElement) {
            // Apply agency-specific resizing
            /*je te laisse reprendre cette partie */
            //logoHeaderElement.classList.remove(...logoHeaderElement.classList); // reset
            //logoHeaderElement.classList.add(`logo-${this.agency}`); // e.g., logo-odivea
        }
    }

    updateFavicon(faviconUrl) {
        // eslint-disable-next-line @lwc/lwc/no-document-query
        let link = document.querySelector("link[rel*='icon']");

        if (!link) {
            link = document.createElement('link');
            link.setAttribute('rel', 'icon');
            document.head.appendChild(link);
        }

        link.setAttribute('href', faviconUrl);
    }
    handleRefresh(){
        localStorage.setItem('fromClick','0');
        //window.scrollTo({ top: 0, behavior: 'smooth' });
        
        setTimeout(() => {
        window.location.reload();
        }, 800);

        //window.location.reload();
        
    }
    handleToggleMenu(event){
        const toogleId = event.currentTarget.dataset.id;
        if(toogleId === '1'){
            this.iconMenuReplaceCross = true;
            const icon =  this.template.querySelector('.iconMenuReplace');
        }
        if(toogleId === '2'){
            this.iconMenuReplaceCross = false;
        }
    }
    handleLearnMoreClick(event){
        this.isLoading = true;
        //event.preventDefault();
        const target =  this.template.querySelector('.headerTopBar');
        /*const newUrl =  window.location.pathname+ '?section=details';
        window.history.pushState({}, 'SUEZ', newUrl);*/
        //alert(newUrl);
        if(target){    
            window.scrollTo({ top: 0, behavior: 'smooth' });

           /* target.scrollIntoView({
                behavior: 'smooth'
            });*/
        }
        const clickedId = event.currentTarget.dataset.id;
        if(clickedId === '1'){
            localStorage.setItem('fromClick','1');
            localStorage.setItem('scrollToTop', 'true');
            /*setTimeout(() => {
                window.location.reload();
                }, 800);*/
            this.cardDataId = '1'
            this.isConnect = false;
            this.isPrincipal = false;
            this.isSuezWater = true;
            this.isAllChild = true;
            this.isAllConnect = false;
            this.isConnectFuids = false;
            this.isWaterAndConnectFluids = true;
            this.servicesFiltered = this.services.filter(service=>service.id !==1);  
            this.servicesFilteredHeader = this.services.filter(service=>service.id ==1);
            const subsectionFilteredInit = this.subsectionWaterData.filter(service=>service.type ==1);
            this.subsectionFilteredWaterData = subsectionFilteredInit.filter(service=>service.id !==3);
            this.subsectionFilteredTwoWaterData = subsectionFilteredInit.filter(service=>service.id ==3);
        } else if(clickedId === '2'){
            localStorage.setItem('fromClick','2');
            localStorage.setItem('scrollToTop', 'true');
            /*setTimeout(() => {
                window.location.reload();
                }, 800);*/
           this.cardDataId = '2'
           this.isConnect = true;
           this.isPrincipal = false;
           this.isConnectFuids = false;
           this.isSuezWater = false;
           this.isAllChild = true;
           this.isAllConnect = true;
           this.isWaterAndConnectFluids = false;
           this.servicesFiltered = this.services.filter(service=>service.id !==2);
           this.servicesFilteredHeader = this.services.filter(service=>service.id ==2);
           this.subsectionFilteredWaterData = this.subsectionWaterData.filter(service=>service.type ==2);
        } else if(clickedId === '3'){
            localStorage.setItem('fromClick','3');
            localStorage.setItem('scrollToTop', 'true');
            /*setTimeout(() => {
                window.location.reload();
                }, 800);*/
            this.cardDataId = '3'
            this.isConnect = false;
            this.isPrincipal = false;
            this.isConnectFuids = true;
            this.isSuezWater = false;
            this.isAllChild = true;
            this.isAllConnect = true;
            this.isWaterAndConnectFluids = true;
            this.servicesFiltered = this.services.filter(service=>service.id !==3);
            this.servicesFilteredHeader = this.services.filter(service=>service.id ==3);

            const subsectionFilteredInit = this.subsectionWaterData.filter(service=>service.type ==3);
            this.subsectionFilteredWaterData = subsectionFilteredInit.filter(service=>service.id !==3);
            this.subsectionFilteredTwoWaterData = subsectionFilteredInit.filter(service=>service.id ==3);
        }
        setTimeout(() => {
            this.isLoading = false;
        },200);
    }

    handleToggle(event) {
        const selectedId = parseInt(event.currentTarget.dataset.id, 10);
        this.faqItems = this.faqItems.map(item => {

                const isSelected = item.id === selectedId;
                const isNowOpen = isSelected ? !item.isOpen : false;
               return {
                id: item.id,
                question: item.question,
                answer: item.answer,
                isOpen: isNowOpen,
                icon: isNowOpen ? 'utility:dash' : 'utility:add'
            };
            
        });
        this.faqItems= [...this.faqItems];
    }
    
    getToggleIcon(item) {
         return item.isOpen ? '-' : '+';
    }
   @wire(CurrentPageReference)
       getStateParameters(currentPageReference) {
        if (currentPageReference) {
                this.startUrl = currentPageReference.state?.startURL || '/';
                console.log('URL d’origine : ', this.startUrl);
            }
        }
    telechargerPDF(event){
        const toogleId = event.currentTarget.dataset.id;
        const link = document.createElement('a');
        if(toogleId === '1'){
            link.href = SwdtPDF;
            link.download = 'SWDT.pdf';
        }
        if(toogleId === '2'){
            link.href = SwitchPDF;
            link.download = 'On_Connect_Switch.pdf';
        }
        if(toogleId === '3'){
            link.href = FluidsPDF;
            link.download = 'On_Connect_Fluids.pdf';
        }
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
    }    
}
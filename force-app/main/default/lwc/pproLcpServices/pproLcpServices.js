import { LightningElement } from 'lwc';
import SuezWaterCard from '@salesforce/resourceUrl/SuezWaterCard0';
import SuezPictos1 from '@salesforce/resourceUrl/SuezPick1';
import SuezPictos1x from '@salesforce/resourceUrl/SuezPick1x';
import SuezPictos2x from '@salesforce/resourceUrl/SuezPick2x';
import SuezPictos3x from '@salesforce/resourceUrl/SuezPick3x';
import ArrowRight from '@salesforce/resourceUrl/ArrowRight';
import SwitchCard0 from '@salesforce/resourceUrl/switchCard0';
import SuezPictos2 from '@salesforce/resourceUrl/SuezPictos2';
import SwitchPictos1x from '@salesforce/resourceUrl/SwitchPick1x';
import SwitchPictos2x from '@salesforce/resourceUrl/SwitchPick2x';
import SwitchPictos3x from '@salesforce/resourceUrl/SwitchPick3x';
import FluidsCard0 from '@salesforce/resourceUrl/FluidsCard0';
import SuezPictos3 from '@salesforce/resourceUrl/SuezPictos3';
import FluidsPictos1x from '@salesforce/resourceUrl/FluidsPictos1x';
import FluidsPictos2x from '@salesforce/resourceUrl/FluidsPictos2x';
import FluidsPictos3x from '@salesforce/resourceUrl/FluidsPictos3x';
export default class PproLcpServices extends LightningElement {
    SuezWaterCard0 = `background-image: url(${SuezWaterCard}); background-size: cover; background-repeat: no-repeat; background-position: 70% center;`;
    SwitchCard0 = `background-image: url(${SwitchCard0}); background-size: cover; background-repeat: no-repeat; background-position: 70% center;`;
    FluidsCard0 = `background-image: url(${FluidsCard0}); background-size: cover; background-repeat: no-repeat; background-position: 70% center;`;
    SuezPictos1 = SuezPictos1;
    suezSrc1Set = `${SuezPictos1x} 1x, ${SuezPictos2x} 2x, ${SuezPictos3x} 3x`;
    ArrowRight = ArrowRight;
    SuezPictos2 = SuezPictos2;
    suezSrc2Set = `${SwitchPictos1x} 1x, ${SwitchPictos2x} 2x, ${SwitchPictos3x} 3x`;
    SuezPictos3 = SuezPictos3;
    suezSrc3Set = `${FluidsPictos1x} 1x, ${FluidsPictos2x} 2x, ${FluidsPictos3x} 3x`;
}
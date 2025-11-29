/**
 * @author Madicke BALDE
 * @description
 */
 export function validatePhone(numTel, estObligatoire) {
    if(!estObligatoire && !numTel){
          return true;
    }
    // Supprime les espaces, tirets et parenthèses
    const nettoye = numTel.replace(/[\s\-().]/g, '');
    // Expression régulière pour les numéros français ou internationaux
    const regex = /^(?:\+33|0)[12345697]\d{8}$/;
    return regex.test(nettoye);

}

  export function   validateEmail(email) {
        const v = (email || '').trim();
        const ok = !v || /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v);
       /*  this.emailFieldClass = ok ? 'input-edit-field' : 'error-input'; */
        return ok;
    }

    
export function estNumeroValide(numero, estObligatoire) {
    const clean = numero.replace(/[\s\-]/g, '');
    if(!estObligatoire && !numero){
        return true;
    }
    // Mobile France : 06 ou 07
    if (/^0[67]\d{8}$/.test(clean)) {
        return true;
    }

    // Fixe France : 01 à 05 ou 09
    if (/^0[1-5|9]\d{8}$/.test(clean)) {
        return true;
    }

    // International hors France : +XX ou 00XX (hors +33 ou 0033)
    if ((/^\+\d{1,3}\d{6,}$/.test(clean) && !clean.startsWith("+33")) ||
        (/^00\d{1,3}\d{6,}$/.test(clean) && !clean.startsWith("0033"))) {
        return true;
    }

    return false;
}

export function estNomValide(valeur){
     // Supprime les espaces en début et fin
    const nettoye = valeur.trim();

    // Vérifie que le champ n'est pas vide
    return nettoye.length > 0;
}
import { LightningElement, api } from 'lwc';
import logo from '@salesforce/resourceUrl/RissalaLogo';
export default class RissalaHome extends LightningElement {
    @api welcomeTitle = 'Espace des assistantes de terrain';
    @api welcomeText = 'Retrouvez les outils de Rissala Charity pour enregistrer les bénéficiaires, suivre les enfants et renseigner les visites.';
    logoUrl = logo;
    get cards() {
        return [
            { id: 'beneficiaires', label: 'Bénéficiaires', icon: 'standard:contact', description: 'Enregistrer et consulter les dossiers des familles.' },
            { id: 'orphelins', label: 'Orphelins', icon: 'standard:record', description: 'Retrouver les enfants liés aux bénéficiaires.' },
            { id: 'visites', label: 'Visites', icon: 'standard:task', description: 'Préparer et consulter le suivi des visites.' }
        ];
    }
    @api focusHeading() { this.template.querySelector('[data-heading]')?.focus(); }
    navigate(event) {
        this.dispatchEvent(new CustomEvent('navigate', { detail: { page: event.currentTarget.dataset.page } }));
    }
}

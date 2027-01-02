import { LightningElement, api } from 'lwc';
import logo from '@salesforce/resourceUrl/RissalaLogo';
export default class RissalaHome extends LightningElement {
    @api welcomeTitle = 'Bienvenue chez Rissala Charity';
    @api welcomeText = 'Un espace dédié aux familles que nous accompagnons. Retrouvez ici les informations de votre dossier et restez en contact avec notre association.';
    logoUrl = logo;
    get cards() {
        return [
            { id: 'dossier', label: 'Mon dossier', icon: 'standard:record', description: 'Retrouvez le suivi de votre dossier.' },
            { id: 'info', label: 'Mes informations', icon: 'standard:contact', description: 'Consultez vos informations personnelles.' },
            { id: 'contact', label: 'Contacter l’association', icon: 'standard:voice_call', description: 'Retrouvez les coordonnées de notre équipe.' }
        ];
    }
    @api focusHeading() { this.template.querySelector('[data-heading]')?.focus(); }
    navigate(event) {
        this.dispatchEvent(new CustomEvent('navigate', { detail: { page: event.currentTarget.dataset.page } }));
    }
}

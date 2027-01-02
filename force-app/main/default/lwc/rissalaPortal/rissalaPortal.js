import { LightningElement, api } from 'lwc';
const MODULES = {
    beneficiaires: { title: 'Bénéficiaires', description: 'Espace de gestion des dossiers des familles.' },
    orphelins: { title: 'Orphelins', description: 'Espace de suivi des enfants liés aux bénéficiaires.' },
    visites: { title: 'Visites', description: 'Espace de saisie et de suivi des visites.' }
};
export default class RissalaPortal extends LightningElement {
    @api welcomeTitle = 'Espace des assistantes de terrain';
    @api welcomeText = 'Retrouvez les outils de Rissala Charity pour enregistrer les bénéficiaires, suivre les enfants et renseigner les visites.';
    // Conservées pour les configurations existantes dans Experience Builder.
    @api contactEmail = '';
    @api contactPhone = '';
    currentPage = 'home';
    get isHome() { return this.currentPage === 'home'; }
    get isBeneficiaries() { return this.currentPage === 'beneficiaires'; }
    get moduleTitle() { return MODULES[this.currentPage]?.title || ''; }
    get moduleDescription() { return MODULES[this.currentPage]?.description || ''; }
    handleNavigate(event) { this.goTo(event.detail.page); }
    goHome() { this.goTo('home'); }
    goTo(page) {
        if (page !== 'home' && !Object.prototype.hasOwnProperty.call(MODULES, page)) return;
        this.currentPage = page;
        requestAnimationFrame(() => {
            if (page === 'home') this.template.querySelector('c-rissala-home')?.focusHeading();
            else if (page === 'beneficiaires') this.template.querySelector('c-rissala-beneficiaries')?.focusHeading();
            else this.template.querySelector('[data-heading]')?.focus();
        });
    }
}

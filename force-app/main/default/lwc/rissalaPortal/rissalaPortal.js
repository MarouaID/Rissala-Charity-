import { LightningElement, api } from 'lwc';
export default class RissalaPortal extends LightningElement {
    @api welcomeTitle = 'Bienvenue chez Rissala Charity';
    @api welcomeText = 'Un espace dédié aux familles que nous accompagnons. Retrouvez ici les informations de votre dossier et restez en contact avec notre association.';
    @api contactEmail = '';
    @api contactPhone = '';
    currentPage = 'home';
    get isHome() { return this.currentPage === 'home'; }
    get isDossier() { return this.currentPage === 'dossier'; }
    get isInfo() { return this.currentPage === 'info'; }
    get isContact() { return this.currentPage === 'contact'; }
    get emailLink() { return this.contactEmail ? 'mailto:' + this.contactEmail : ''; }
    get phoneLink() { return this.contactPhone ? 'tel:' + this.contactPhone.replace(/[^+0-9]/g, '') : ''; }
    get hasNoContact() { return !this.contactEmail && !this.contactPhone; }
    handleNavigate(event) { this.goTo(event.detail.page); }
    navigate(event) { this.goTo(event.currentTarget.dataset.page); }
    goTo(page) {
        if (!['home', 'dossier', 'info', 'contact'].includes(page)) return;
        this.currentPage = page;
        requestAnimationFrame(() => {
            if (page === 'home') this.template.querySelector('c-rissala-home')?.focusHeading();
            else this.template.querySelector('[data-heading]')?.focus();
        });
    }
}

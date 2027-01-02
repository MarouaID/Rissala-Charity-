import { LightningElement, api } from 'lwc';
const FIELDS = [
    'Name', 'Date_de_naissance__c', 'CIN__c', 'Telephone__c', 'Email__c',
    'Adresse__c', 'Ville__c', 'Situation_familiale__c', 'Profession__c',
    'Revenu_mensuel__c', 'Statut__c'
];
export default class RissalaBeneficiaries extends LightningElement {
    fields = FIELDS;
    mode = 'browse';
    selectedId;
    editing = false;
    message = '';
    get isBrowse() { return this.mode === 'browse'; }
    get isCreate() { return this.mode === 'create'; }
    get browseClass() { return this.isBrowse ? 'tab active' : 'tab'; }
    get createClass() { return this.isCreate ? 'tab active' : 'tab'; }
    @api focusHeading() { this.template.querySelector('[data-heading]')?.focus(); }
    goBack() { this.dispatchEvent(new CustomEvent('back')); }
    showBrowse() { this.mode = 'browse'; this.editing = false; this.message = ''; }
    showCreate() { this.mode = 'create'; this.editing = false; this.message = ''; }
    handleSelect(event) {
        this.selectedId = event.detail.recordId;
        this.editing = false;
        this.message = '';
    }
    startEdit() { this.editing = true; this.message = ''; }
    cancelEdit() { this.editing = false; }
    handleSuccess(event) {
        this.selectedId = event.detail.id;
        this.mode = 'browse';
        this.editing = false;
        this.message = 'Le dossier a été enregistré.';
    }
}

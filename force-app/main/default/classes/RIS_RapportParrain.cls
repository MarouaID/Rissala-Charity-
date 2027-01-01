// Point d'entrée pour le Flow : rédige et envoie le rapport annuel au parrain, en arrière-plan.
public with sharing class RIS_RapportParrain {

    @InvocableMethod(label='Envoyer le rapport annuel au parrain' description='Rédige avec l\'IA un message de nouvelles et l\'envoie par e-mail au parrain de l\'enfant')
    public static void envoyer(List<Id> visiteIds) {
        if (visiteIds == null || visiteIds.isEmpty()) {
            return;
        }
        // L'appel à Gemini se fait en arrière-plan
        System.enqueueJob(new EnvoiJob(visiteIds));
    }

    // Le travail en arrière-plan, autorisé à appeler l'extérieur
    public class EnvoiJob implements Queueable, Database.AllowsCallouts {
        private List<Id> ids;

        public EnvoiJob(List<Id> ids) {
            this.ids = ids;
        }

        public void execute(QueueableContext ctx) {
            RIS_RapportParrainService.envoyerRapports(ids);
        }
    }
}
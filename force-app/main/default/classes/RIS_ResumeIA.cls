// Point d'entrée pour le Flow : lance l'analyse des visites en arrière-plan.
public with sharing class RIS_ResumeIA {

    @InvocableMethod(label='Générer le résumé IA' description='Envoie la visite à Gemini : résumé, niveau d\'urgence et évolution depuis la visite précédente')
    public static void genererResumes(List<Id> visiteIds) {
        if (visiteIds == null || visiteIds.isEmpty()) {
            return;
        }
        // L'appel à Gemini se fait en arrière-plan
        System.enqueueJob(new GenerationJob(visiteIds));
    }

    // Le travail en arrière-plan, autorisé à appeler l'extérieur
    public class GenerationJob implements Queueable, Database.AllowsCallouts {
        private List<Id> ids;

        public GenerationJob(List<Id> ids) {
            this.ids = ids;
        }

        public void execute(QueueableContext ctx) {
            RIS_ResumeIAService.analyserVisites(ids);
        }
    }
}
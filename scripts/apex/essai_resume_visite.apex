Visite__c v = [SELECT Id FROM Visite__c WHERE Name = 'VIS-0001'];
RIS_ResumeIA.genererResumes(new List<Id>{ v.Id });
System.debug('Résumé demandé pour VIS-0001, attendez quelques secondes.');
public with sharing class SOQLDemoClass {

    public static void getAccountsWithAggregate(String industryFilter) {
        List<Account> accounts = [
            SELECT Id, Name, Industry
            FROM Account
            WHERE Industry = :industryFilter
        ];

        Map<Id, Account> accountMap = new Map<Id, Account>(accounts);

        List<AggregateResult> opportunityStats = [
            SELECT AccountId,
                   COUNT(Id) opportunityCount,
                   SUM(Amount) totalOpportunityAmount,
                   AVG(Amount) averageOpportunityAmount
            FROM Opportunity
            WHERE AccountId IN :accountMap.keySet()
            GROUP BY AccountId
        ];

        for (AggregateResult stat : opportunityStats) {
            Id accountId = (Id) stat.get('AccountId');
            Integer opportunityCount = (Integer) stat.get('opportunityCount');
            Decimal totalAmount = (Decimal) stat.get('totalOpportunityAmount');
            Decimal averageAmount = (Decimal) stat.get('averageOpportunityAmount');

            Account accountRecord = accountMap.get(accountId);

            System.debug('Account: ' + accountRecord.Name);
            System.debug('Total Opportunities: ' + opportunityCount);
            System.debug('Total Opportunity Amount: ' + totalAmount);
            System.debug('Average Opportunity Amount: ' + averageAmount);
        }
    }

    public static Set<String> getContactsByAccount(Id accountId) {
        Set<String> contactNames = new Set<String>();

        List<Account> accountsWithContacts = [
            SELECT Id, Name, 
                   (SELECT Id, FirstName, LastName FROM Contacts)
            FROM Account
            WHERE Id = :accountId
        ];

        for (Account accountRecord : accountsWithContacts) {
            for (Contact contactRecord : accountRecord.Contacts) {
                contactNames.add(contactRecord.FirstName + ' ' + contactRecord.LastName);
            }
        }

        for (String name : contactNames) {
            System.debug('Contact: ' + name);
        }

        return contactNames;
    }

    public static Map<Id, String> getAccountNameFromContact(List<Id> contactIds) {
        Map<Id, String> contactAccountMap = new Map<Id, String>();

        List<Contact> contacts = [
            SELECT Id, FirstName, LastName, Account.Name
            FROM Contact
            WHERE Id IN :contactIds
        ];

        for (Contact contactRecord : contacts) {
            if (contactRecord.Account != null) {
                String formattedName = contactRecord.Account.Name.toUpperCase() + ' - ' + contactRecord.FirstName + ' ' + contactRecord.LastName;
                contactAccountMap.put(contactRecord.Id, formattedName);
                System.debug('ContactId: ' + contactRecord.Id + ' | ' + formattedName);
            }
        }

        return contactAccountMap;
    }
}
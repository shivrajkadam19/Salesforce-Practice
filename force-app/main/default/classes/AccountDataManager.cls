public class AccountDataManager {
    
    public static Integer totalAccounts = 0;
    
    public final String ORG_NAME = 'Trailhead Org';
    
    private List<Account> allAccounts;
    private Map<Id, List<Contact>> accountContactsMap;

    public AccountDataManager() {
        allAccounts = new List<Account>();
        accountContactsMap = new Map<Id, List<Contact>>();
        System.debug('AccountDataManager Constructor called');
    }

    public Map<String, List<Account>> getAccountsGroupByIndustry(List<String> industries) {
        if (industries == null || industries.isEmpty()) {
            return new Map<String, List<Account>>();
        }

        Map<String, List<Account>> industryAccountMap = new Map<String, List<Account>>();

        try {
            allAccounts = [
                SELECT Id, Name, Industry
                FROM Account
                WHERE Industry IN :industries
            ];

            if (allAccounts.isEmpty()) {
                return new Map<String, List<Account>>();
            }

            for (Account acc : allAccounts) {
                String industry = acc.Industry;
                if (!industryAccountMap.containsKey(industry)) {
                    industryAccountMap.put(industry, new List<Account>());
                }
                industryAccountMap.get(industry).add(acc);
                totalAccounts++;
            }

            System.debug('Grouped Accounts by Industry → ' + industryAccountMap);

        } catch (Exception e) {
            System.debug('Exception in getAccountsGroupByIndustry → ' + e.getMessage());
            return new Map<String, List<Account>>();
        }
        return industryAccountMap;
    }

    public Map<String, Set<String>> getUniqueAccountEmailsByIndustry(List<String> industries) {
        if (industries == null || industries.isEmpty()) {
            return new Map<String, Set<String>>();
        }

        Map<String, Set<String>> industryEmailMap = new Map<String, Set<String>>();

        try {
            allAccounts = [
                SELECT Id, Industry, (SELECT Email FROM Contacts)
                FROM Account
                WHERE Industry IN :industries
            ];

            if (allAccounts.isEmpty()) {
                return new Map<String, Set<String>>();
            }

            for (Account acc : allAccounts) {
                String industry = acc.Industry;
                for (Contact con : acc.Contacts) {
                    String email = con.Email;
                    if (String.isBlank(email)) {
                        continue;
                    }
                    if (!industryEmailMap.containsKey(industry)) {
                        industryEmailMap.put(industry, new Set<String>());
                    }
                    industryEmailMap.get(industry).add(email);
                }
                totalAccounts++;
            }

            System.debug('Grouped Emails by Industry → ' + industryEmailMap);

        } catch (Exception e) {
            System.debug('Exception in getUniqueAccountEmailsByIndustry → ' + e.getMessage());
            return new Map<String, Set<String>>();
        }
        return industryEmailMap;
    }

    public List<Account> getAccountsByDynamicField(String fieldName, String value) {
        
        Map<String, Schema.SObjectField> fieldMap = Schema.SObjectType.Account.fields.getMap();
        if (String.isBlank(fieldName) || !fieldMap.containsKey(fieldName)) {
            System.debug('Invalid or missing field: ' + fieldName);
            return new List<Account>();
        }

        if (String.isBlank(value)) {
            System.debug('Value is null or empty');
            return new List<Account>();
        }

        List<Account> resultList = new List<Account>();

        try {
            String queryStr = 'SELECT Id, Name, ' + fieldName +
                              ' FROM Account WHERE ' + fieldName + ' = :value';

            System.debug('Dynamic Query → ' + queryStr);

            resultList = Database.query(queryStr);

            if (resultList.isEmpty()) {
                System.debug('No matching records found.');
                return new List<Account>();
            }

            for (Account acc : resultList) {
                totalAccounts++;
            }

            System.debug('Total records retrieved: ' + resultList.size());

            return resultList;

        } catch (Exception e) {
            System.debug('Exception in getAccountsByDynamicField → ' + e.getMessage());
            return new List<Account>();
        }
    }
}
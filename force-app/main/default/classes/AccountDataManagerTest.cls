@isTest
private class AccountDataManagerTest {
    
    @TestSetup
    static void setupTestData() {
        List<Account> testAccounts = new List<Account>();
        testAccounts.add(new Account(Name = 'Tech Corp', Industry = 'Technology'));
        testAccounts.add(new Account(Name = 'Finance Inc', Industry = 'Finance'));
        testAccounts.add(new Account(Name = 'Health Co', Industry = 'Healthcare'));
        testAccounts.add(new Account(Name = 'No Industry')); // No Industry for negative testing
        
        insert testAccounts;
        
        List<Contact> testContacts = new List<Contact>();
        testContacts.add(new Contact(AccountId = testAccounts[0].Id, LastName = 'Tech Contact', Email = 'tech@corp.com'));
        testContacts.add(new Contact(AccountId = testAccounts[0].Id, LastName = 'Tech Contact 2', Email = 'tech2@corp.com'));
        testContacts.add(new Contact(AccountId = testAccounts[1].Id, LastName = 'Finance Contact', Email = 'finance@inc.com'));
        testContacts.add(new Contact(AccountId = testAccounts[1].Id, LastName = 'Finance Contact 2')); // No email
        testContacts.add(new Contact(AccountId = testAccounts[2].Id, LastName = 'Health Contact', Email = 'health@co.com'));
        
        insert testContacts;
    }
    
    @isTest
    static void testConstructor() {
        Test.startTest();
        AccountDataManager manager = new AccountDataManager();
        Test.stopTest();
        
        System.assertNotEquals(null, manager, 'AccountDataManager instance should be created');
    }
    
    @isTest
    static void testGetAccountsGroupByIndustry_ValidIndustries() {
        List<String> industries = new List<String>{'Technology', 'Finance'};
        AccountDataManager manager = new AccountDataManager();
        
        Test.startTest();
        Map<String, List<Account>> result = manager.getAccountsGroupByIndustry(industries);
        Test.stopTest();
        
        System.assertEquals(2, result.size(), 'Map should contain two industries');
        System.assert(result.containsKey('Technology'), 'Map should contain Technology key');
        System.assert(result.containsKey('Finance'), 'Map should contain Finance key');
        System.assertEquals(1, result.get('Technology').size(), 'Technology should have one account');
        System.assertEquals(1, result.get('Finance').size(), 'Finance should have one account');
        System.assertEquals(2, AccountDataManager.totalAccounts, 'totalAccounts should be 2');
    }
    
    @isTest
    static void testGetAccountsGroupByIndustry_NullIndustries() {
        AccountDataManager manager = new AccountDataManager();
        
        Test.startTest();
        Map<String, List<Account>> result = manager.getAccountsGroupByIndustry(null);
        Test.stopTest();
        
        System.assertEquals(0, result.size(), 'Map should be empty for null industries');
        System.assertEquals(0, AccountDataManager.totalAccounts, 'totalAccounts should be 0');
    }
    
    @isTest
    static void testGetAccountsGroupByIndustry_EmptyIndustries() {
        AccountDataManager manager = new AccountDataManager();
        
        Test.startTest();
        Map<String, List<Account>> result = manager.getAccountsGroupByIndustry(new List<String>());
        Test.stopTest();
        
        System.assertEquals(0, result.size(), 'Map should be empty for empty industries');
        System.assertEquals(0, AccountDataManager.totalAccounts, 'totalAccounts should be 0');
    }
    
    @isTest
    static void testGetAccountsGroupByIndustry_BulkTest() {
        List<Account> bulkAccounts = new List<Account>();
        for (Integer i = 0; i < 200; i++) {
            bulkAccounts.add(new Account(Name = 'Bulk Account ' + i, Industry = 'Technology'));
        }
        insert bulkAccounts;
        
        AccountDataManager manager = new AccountDataManager();
        
        Test.startTest();
        Map<String, List<Account>> result = manager.getAccountsGroupByIndustry(new List<String>{'Technology'});
        Test.stopTest();
        
        System.assertEquals(1, result.size(), 'Map should contain one industry');
        System.assertEquals(200, result.get('Technology').size(), 'Technology should have 200 accounts');
        System.assertEquals(200, AccountDataManager.totalAccounts, 'totalAccounts should be 200');
    }
    
    @isTest
    static void testGetUniqueAccountEmailsByIndustry_ValidIndustries() {
        List<String> industries = new List<String>{'Technology', 'Finance'};
        AccountDataManager manager = new AccountDataManager();
        
        Test.startTest();
        Map<String, Set<String>> result = manager.getUniqueAccountEmailsByIndustry(industries);
        Test.stopTest();
        
        System.assertEquals(2, result.size(), 'Map should contain two industries');
        System.assert(result.containsKey('Technology'), 'Map should contain Technology key');
        System.assert(result.containsKey('Finance'), 'Map should contain Finance key');
        System.assertEquals(2, result.get('Technology').size(), 'Technology should have two emails');
        System.assertEquals(1, result.get('Finance').size(), 'Finance should have one email');
        System.assert(result.get('Technology').contains('tech@corp.com'), 'Technology should contain tech@corp.com');
        System.assertEquals(2, AccountDataManager.totalAccounts, 'totalAccounts should be 2');
    }
    
    @isTest
    static void testGetUniqueAccountEmailsByIndustry_NullEmails() {
        List<String> industries = new List<String>{'Finance'};
        AccountDataManager manager = new AccountDataManager();
        
        Test.startTest();
        Map<String, Set<String>> result = manager.getUniqueAccountEmailsByIndustry(industries);
        Test.stopTest();
        
        System.assertEquals(1, result.size(), 'Map should contain one industry');
        System.assertEquals(1, result.get('Finance').size(), 'Finance should have one email');
        System.assertEquals(1, AccountDataManager.totalAccounts, 'totalAccounts should be 1');
    }
    
    @isTest
    static void testGetUniqueAccountEmailsByIndustry_NullIndustries() {
        AccountDataManager manager = new AccountDataManager();
        
        Test.startTest();
        Map<String, Set<String>> result = manager.getUniqueAccountEmailsByIndustry(null);
        Test.stopTest();
        
        System.assertEquals(0, result.size(), 'Map should be empty for null industries');
        System.assertEquals(0, AccountDataManager.totalAccounts, 'totalAccounts should be 0');
    }
    
    @isTest
    static void testGetUniqueAccountEmailsByIndustry_BulkTest() {
        List<Contact> bulkContacts = new List<Contact>();
        Account acc = [SELECT Id FROM Account WHERE Industry = 'Technology' LIMIT 1];
        for (Integer i = 0; i < 200; i++) {
            bulkContacts.add(new Contact(AccountId = acc.Id, LastName = 'Bulk Contact ' + i, Email = 'bulk' + i + '@test.com'));
        }
        insert bulkContacts;
        
        AccountDataManager manager = new AccountDataManager();
        
        Test.startTest();
        Map<String, Set<String>> result = manager.getUniqueAccountEmailsByIndustry(new List<String>{'Technology'});
        Test.stopTest();
        
        System.assertEquals(1, result.size(), 'Map should contain one industry');
        System.assertEquals(200, result.get('Technology').size(), 'Technology should have 200 unique emails');
        System.assertEquals(1, AccountDataManager.totalAccounts, 'totalAccounts should be 1');
    }
    
    @isTest
    static void testGetAccountsByDynamicField_ValidField() {
        AccountDataManager manager = new AccountDataManager();
        
        Test.startTest();
        List<Account> result = manager.getAccountsByDynamicField('Industry', 'Technology');
        Test.stopTest();
        
        System.assertEquals(1, result.size(), 'Should return one account for Technology industry');
        System.assertEquals('Tech Corp', result[0].Name, 'Account name should be Tech Corp');
        System.assertEquals(1, AccountDataManager.totalAccounts, 'totalAccounts should be 1');
    }
    
    @isTest
    static void testGetAccountsByDynamicField_InvalidField() {
        AccountDataManager manager = new AccountDataManager();
        
        Test.startTest();
        List<Account> result = manager.getAccountsByDynamicField('InvalidField', 'Technology');
        Test.stopTest();
        
        System.assertEquals(0, result.size(), 'Should return empty list for invalid field');
        System.assertEquals(0, AccountDataManager.totalAccounts, 'totalAccounts should be 0');
    }
    
    @isTest
    static void testGetAccountsByDynamicField_NullField() {
        AccountDataManager manager = new AccountDataManager();
        
        Test.startTest();
        List<Account> result = manager.getAccountsByDynamicField(null, 'Technology');
        Test.stopTest();
        
        System.assertEquals(0, result.size(), 'Should return empty list for null field');
        System.assertEquals(0, AccountDataManager.totalAccounts, 'totalAccounts should be 0');
    }
    
    @isTest
    static void testGetAccountsByDynamicField_BulkTest() {
        List<Account> bulkAccounts = new List<Account>();
        for (Integer i = 0; i < 200; i++) {
            bulkAccounts.add(new Account(Name = 'Bulk Account ' + i, Industry = 'Technology'));
        }
        insert bulkAccounts;
        
        AccountDataManager manager = new AccountDataManager();
        
        Test.startTest();
        List<Account> result = manager.getAccountsByDynamicField('Industry', 'Technology');
        Test.stopTest();
        
        System.assertEquals(200, result.size(), 'Should return 200 accounts for Technology industry');
        System.assertEquals(200, AccountDataManager.totalAccounts, 'totalAccounts should be 200');
    }
}
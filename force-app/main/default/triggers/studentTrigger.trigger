trigger studentTrigger on Student__c (after delete,after insert) {
    System.debug('this trigger run whenever student record is deleted or inserted');
    if(Trigger.isDelete){
        System.debug('this is delete operation');
    }
    if(Trigger.isInsert){
        System.debug('this is insert operation');
    }
}
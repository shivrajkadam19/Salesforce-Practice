import { LightningElement, wire, track } from 'lwc';
import getStudents from '@salesforce/apex/StudentController.getStudents';

const columns = [
    { label: 'Owner', fieldName: 'OwnerId' },
    { label: 'Student Name', fieldName: 'Name' }
];

export default class BasicDatatable extends LightningElement {
    @track data = [];
    columns = columns;

    @wire(getStudents)
    wiredStudents({ error, data }) {
        if (data) {
            this.data = data;
        } else if (error) {
            console.error('Error fetching students: ', error);
        }
    }
}

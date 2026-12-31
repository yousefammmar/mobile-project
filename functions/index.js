// Yousef (Task 1) | Screens 2, 9, 12, 15–16, 21 | Widgets pp. 12–13, 20, 23, 26–27, 32 | Firebase p. 11 | Firebase Admin setup and Cloud Function entry point. | Shared with Joanne, Member 3, Member 4
const { initializeApp } = require('firebase-admin/app');

// _______________ IMPORTS _______________


// Firebase Initialization
initializeApp();

// هون بنعمل initialize للفايربيس مرة وحدة
// عشان كل الفنكشنز تستخدم نفس الاتصال


// CUSTOMER SECTION

//Set Customer Role
const { setCustomerRole } =
    require('./set_customer_role');


// MECHANIC SECTION

//Create Mechanic Account
const { createMechanic } =
    require('./create_mechanic');


// REQUEST SECTION

//Generate Request Number
const { numberRequest } =
    require('./number_request');


// NOTIFICATION SECTION

//Send Request Notifications
const { notifyOnRequestChange } =
    require('./notify_on_request_change');


// _______________ EXPORTS _______________

//Customer Functions
exports.setCustomerRole = setCustomerRole;

//Mechanic Functions
exports.createMechanic = createMechanic;

//Request Functions
exports.numberRequest = numberRequest;

//Notification Functions
exports.notifyOnRequestChange = notifyOnRequestChange;


// عشان نضل متذكرين هاض الملف هو نقطة البداية
// لكل الفنكشنز الموجودة عنا
// كل ما نضيف فنكشن جديدة بملف لحالها
// لازم نستدعيها هون ونعملها export
// عشان الفايربيس يقدر يتعرف عليها
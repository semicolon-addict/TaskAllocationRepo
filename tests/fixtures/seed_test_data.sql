-- Deterministic synthetic demo tenants. Never use production personal, credential or address data.
-- Fixture login passwords are validated only by the local web fixture mode, not stored in PostgreSQL.

INSERT INTO org.organisations (id, code, name) VALUES
('10000000-0000-0000-0000-000000000001','DEMO','Demo Company Pvt Ltd'),
('10000000-0000-0000-0000-000000000002','RIVAL','Rival Tenant Isolation Ltd');

INSERT INTO org.legal_entities (id, organisation_id, code, name) VALUES
('11000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','DEMO-IN','Demo Company India'),
('11000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000002','RIVAL-IN','Rival Isolation India');

INSERT INTO org.departments (id, organisation_id, code, name) VALUES
('12000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','PEOPLE','People Operations'),
('12000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000002','PEOPLE','People Operations');

INSERT INTO org.locations (id, organisation_id, code, name) VALUES
('13000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','PUNE-HQ','Pune Headquarters'),
('13000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000002','MUM-HQ','Mumbai Headquarters');

INSERT INTO iam.users (id, organisation_id, display_name, primary_email) VALUES
('20000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','Demo Admin','demo.admin@demo-company.test'),
('20000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000001','Aisha Khan','employee@demo-company.test'),
('20000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000002','Rival HR Officer','hr@rival-tenant.test'),
('20000000-0000-0000-0000-000000000004','10000000-0000-0000-0000-000000000001','Demo Worker','worker@demo-company.test'),
('20000000-0000-0000-0000-000000000005','10000000-0000-0000-0000-000000000001','Neha Verma','hr@demo-company.test'),
('20000000-0000-0000-0000-000000000006','10000000-0000-0000-0000-000000000001','Rohan Mehta','manager@demo-company.test'),
('20000000-0000-0000-0000-000000000007','10000000-0000-0000-0000-000000000001','Priya Nair','finance@demo-company.test');

INSERT INTO iam.user_identities
(id, organisation_id, user_id, realm, issuer, subject, verified_at) VALUES
('21000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001',
 '20000000-0000-0000-0000-000000000001','INTERNAL','https://id.example.test/realms/demo-internal','demo.admin@demo-company.test',now()),
('21000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000001',
 '20000000-0000-0000-0000-000000000002','FORMER_EMPLOYEE','https://id.example.test/realms/demo-former','employee@demo-company.test',now()),
('21000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000002',
 '20000000-0000-0000-0000-000000000003','INTERNAL','https://id.example.test/realms/rival-internal','hr@rival-tenant.test',now()),
('21000000-0000-0000-0000-000000000004','10000000-0000-0000-0000-000000000001',
 '20000000-0000-0000-0000-000000000004','SERVICE','https://id.example.test/realms/demo-service','worker@demo-company.test',now()),
('21000000-0000-0000-0000-000000000005','10000000-0000-0000-0000-000000000001',
 '20000000-0000-0000-0000-000000000005','INTERNAL','https://id.example.test/realms/demo-internal','hr@demo-company.test',now()),
('21000000-0000-0000-0000-000000000006','10000000-0000-0000-0000-000000000001',
 '20000000-0000-0000-0000-000000000006','INTERNAL','https://id.example.test/realms/demo-internal','manager@demo-company.test',now()),
('21000000-0000-0000-0000-000000000007','10000000-0000-0000-0000-000000000001',
 '20000000-0000-0000-0000-000000000007','INTERNAL','https://id.example.test/realms/demo-internal','finance@demo-company.test',now());

INSERT INTO iam.roles (id, organisation_id, code, name, system_role) VALUES
('22000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','DEMO_ADMIN','Demo Admin',true),
('22000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000002','HR_OFFICER','HR Officer',true),
('22000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000001','WORKER','Worker',true),
('22000000-0000-0000-0000-000000000004','10000000-0000-0000-0000-000000000001','HR_CASE_OFFICER','HR Case Officer',true),
('22000000-0000-0000-0000-000000000005','10000000-0000-0000-0000-000000000001','PEOPLE_MANAGER','People Manager',true),
('22000000-0000-0000-0000-000000000006','10000000-0000-0000-0000-000000000001','FINANCE_OPERATIONS','Finance Operations',true);

INSERT INTO iam.role_permissions (organisation_id, role_id, permission_id)
SELECT '10000000-0000-0000-0000-000000000001',
       '22000000-0000-0000-0000-000000000001', id
FROM iam.permissions
WHERE code IN (
  'user.read','access.manage','employee.read','case.read','case.create','case.update',
  'workflow.manage','approval.manager','approval.finance','approval.hr','document.manage',
  'document.audit','delivery.manage','notification.manage','settlement.read','settlement.manage',
  'legal.hold.manage','audit.read'
);

INSERT INTO iam.role_permissions (organisation_id, role_id, permission_id)
SELECT '10000000-0000-0000-0000-000000000002',
       '22000000-0000-0000-0000-000000000002', id
FROM iam.permissions
WHERE code IN ('user.read','employee.read','case.read','case.create','case.update');

INSERT INTO iam.role_permissions (organisation_id, role_id, permission_id)
SELECT '10000000-0000-0000-0000-000000000001',
       '22000000-0000-0000-0000-000000000003', id
FROM iam.permissions
WHERE code IN ('employee.read','case.read','case.update','document.manage','delivery.manage');

INSERT INTO iam.role_permissions (organisation_id, role_id, permission_id)
SELECT '10000000-0000-0000-0000-000000000001',
       '22000000-0000-0000-0000-000000000004', id
FROM iam.permissions
WHERE code IN (
  'user.read','employee.read','case.read','case.create','case.update',
  'approval.hr','document.manage','delivery.manage','audit.read'
);

INSERT INTO iam.role_permissions (organisation_id, role_id, permission_id)
SELECT '10000000-0000-0000-0000-000000000001',
       '22000000-0000-0000-0000-000000000005', id
FROM iam.permissions
WHERE code IN ('employee.read','case.read','approval.manager');

INSERT INTO iam.role_permissions (organisation_id, role_id, permission_id)
SELECT '10000000-0000-0000-0000-000000000001',
       '22000000-0000-0000-0000-000000000006', id
FROM iam.permissions
WHERE code IN ('employee.read','case.read','approval.finance','settlement.read','settlement.manage');

INSERT INTO iam.user_role_assignments
(id, organisation_id, user_id, role_id, granted_by) VALUES
('23000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001',
 '20000000-0000-0000-0000-000000000001','22000000-0000-0000-0000-000000000001',
 '20000000-0000-0000-0000-000000000001'),
('23000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000002',
 '20000000-0000-0000-0000-000000000003','22000000-0000-0000-0000-000000000002',
 '20000000-0000-0000-0000-000000000003'),
('23000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000001',
 '20000000-0000-0000-0000-000000000004','22000000-0000-0000-0000-000000000003',
 '20000000-0000-0000-0000-000000000001'),
('23000000-0000-0000-0000-000000000004','10000000-0000-0000-0000-000000000001',
 '20000000-0000-0000-0000-000000000005','22000000-0000-0000-0000-000000000004',
 '20000000-0000-0000-0000-000000000001'),
('23000000-0000-0000-0000-000000000005','10000000-0000-0000-0000-000000000001',
 '20000000-0000-0000-0000-000000000006','22000000-0000-0000-0000-000000000005',
 '20000000-0000-0000-0000-000000000001'),
('23000000-0000-0000-0000-000000000006','10000000-0000-0000-0000-000000000001',
 '20000000-0000-0000-0000-000000000007','22000000-0000-0000-0000-000000000006',
 '20000000-0000-0000-0000-000000000001');

INSERT INTO employee.employees
(id, organisation_id, linked_user_id, employee_number, legal_entity_id, department_id, location_id,
 manager_employee_id, full_name, personal_email, status) VALUES
('30000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001',
 '20000000-0000-0000-0000-000000000002','EMP-DEMO-001',
 '11000000-0000-0000-0000-000000000001','12000000-0000-0000-0000-000000000001',
 '13000000-0000-0000-0000-000000000001',NULL,'Aisha Khan','employee@demo-company.test','EXITED'),
('30000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000002',
 NULL,'EMP-RIVAL-001','11000000-0000-0000-0000-000000000002',
 '12000000-0000-0000-0000-000000000002','13000000-0000-0000-0000-000000000002',
 NULL,'Rival Employee','employee@rival-tenant.test','EXITED'),
('30000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000001',
 '20000000-0000-0000-0000-000000000006','EMP-DEMO-010',
 '11000000-0000-0000-0000-000000000001','12000000-0000-0000-0000-000000000001',
 '13000000-0000-0000-0000-000000000001',NULL,'Rohan Mehta','manager@demo-company.test','ACTIVE');

UPDATE employee.employees
SET manager_employee_id = '30000000-0000-0000-0000-000000000003'
WHERE id = '30000000-0000-0000-0000-000000000001';

INSERT INTO employee.employment_records
(id, organisation_id, employee_id, designation, employment_type, joining_date, employment_end_date,
 payroll_reference, source_system, source_version, valid_from, valid_to) VALUES
('30500000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001',
 '30000000-0000-0000-0000-000000000001','Senior Product Analyst','FULL_TIME',
 '2021-04-12','2026-06-30','DEMO-PAY-001','DEMO_HRIS','2026.06','2021-04-12',NULL),
('30500000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000002',
 '30000000-0000-0000-0000-000000000002','Software Engineer','FULL_TIME',
 '2022-02-01','2026-06-01','RIVAL-PAY-001','RIVAL_HRIS','2026.06','2022-02-01',NULL);

INSERT INTO case_mgmt.employment_snapshots
(id, organisation_id, employee_id, employee_number, full_name, designation, employment_type,
 legal_entity_id, department_id, location_id, manager_employee_id, joining_date, personal_email,
 canonical_payload, source_hash, captured_from, captured_by) VALUES
('31000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001',
 '30000000-0000-0000-0000-000000000001','EMP-DEMO-001','Aisha Khan','Senior Product Analyst','FULL_TIME',
 '11000000-0000-0000-0000-000000000001','12000000-0000-0000-0000-000000000001',
 '13000000-0000-0000-0000-000000000001','30000000-0000-0000-0000-000000000003',
 '2021-04-12','employee@demo-company.test',
 '{"employee_number":"EMP-DEMO-001","full_name":"Aisha Khan","department":"People Operations"}',
 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','DEMO_SEED',
 '20000000-0000-0000-0000-000000000005'),
('31000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000002',
 '30000000-0000-0000-0000-000000000002','EMP-RIVAL-001','Rival Employee','Software Engineer','FULL_TIME',
 '11000000-0000-0000-0000-000000000002','12000000-0000-0000-0000-000000000002',
 '13000000-0000-0000-0000-000000000002',NULL,'2022-02-01','employee@rival-tenant.test',
 '{"employee_number":"EMP-RIVAL-001","full_name":"Rival Employee"}',
 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb','DEMO_SEED',
 '20000000-0000-0000-0000-000000000003');

INSERT INTO case_mgmt.separation_cases
(id, organisation_id, case_number, employee_id, employment_snapshot_id, separation_type,
 last_working_date, status, classification, case_owner_user_id, opened_at, created_by) VALUES
('40000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001',
 'CSE-2026-001','30000000-0000-0000-0000-000000000001',
 '31000000-0000-0000-0000-000000000001','VOLUNTARY','2026-06-30','ACTIVE','CONFIDENTIAL',
 '20000000-0000-0000-0000-000000000005',now(),
 '20000000-0000-0000-0000-000000000005'),
('40000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000002',
 'RIVAL-SEP-001','30000000-0000-0000-0000-000000000002',
 '31000000-0000-0000-0000-000000000002','VOLUNTARY','2026-06-01','ACTIVE','CONFIDENTIAL',
 '20000000-0000-0000-0000-000000000003',now(),
 '20000000-0000-0000-0000-000000000003');

INSERT INTO case_mgmt.case_participants
(id, organisation_id, case_id, user_id, relationship) VALUES
('41000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001',
 '40000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000002','EMPLOYEE'),
('41000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000001',
 '40000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000005','CASE_OFFICER'),
('41000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000001',
 '40000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000006','APPROVER');

INSERT INTO delivery.delivery_orders
(id, organisation_id, case_id, order_number, recipient_name, recipient_phone_ciphertext,
 recipient_address_ciphertext, postal_code, verified_at, status, created_by) VALUES
('70000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001',
 '40000000-0000-0000-0000-000000000001','CDO-2026-001','Aisha Khan',
 decode('64656d6f2d70686f6e65','hex'),decode('64656d6f2d61646472657373','hex'),
 '411001',now(),'DELIVERED','20000000-0000-0000-0000-000000000005');

INSERT INTO delivery.shipments
(id, organisation_id, delivery_order_id, provider_code, provider_shipment_id,
 merchant_reference, awb, canonical_status, provider_status, status_rank, estimated_delivery_at,
 picked_up_at, delivered_at) VALUES
('71000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001',
 '70000000-0000-0000-0000-000000000001','MANUAL_DEMO','DEMO-SHIP-001',
 'DEMO-CSE-2026-001-PACKAGE','DEMOAWB0001','DELIVERED','Delivered',50,
 '2026-06-08T18:00:00+05:30','2026-06-05T09:20:00+05:30','2026-06-06T16:45:00+05:30');

INSERT INTO delivery.shipment_events
(id, organisation_id, shipment_id, provider_event_id, canonical_status, provider_status,
 status_rank, event_time, location, description, payload_hash, sanitized_payload) VALUES
('72000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001',
 '71000000-0000-0000-0000-000000000001','DEMO-EVENT-001','PICKED_UP','Package prepared',
 10,'2026-06-04T11:00:00+05:30','Pune fulfilment desk','Official document package sealed',
 '1111111111111111111111111111111111111111111111111111111111111111',
 '{"provider":"manual_demo","status":"Package prepared"}'),
('72000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000001',
 '71000000-0000-0000-0000-000000000001','DEMO-EVENT-002','IN_TRANSIT','In transit',
 20,'2026-06-05T09:20:00+05:30','Mumbai sorting centre','Package reached sorting centre',
 '2222222222222222222222222222222222222222222222222222222222222222',
 '{"provider":"manual_demo","status":"In transit"}'),
('72000000-0000-0000-0000-000000000003','10000000-0000-0000-0000-000000000001',
 '71000000-0000-0000-0000-000000000001','DEMO-EVENT-003','OUT_FOR_DELIVERY','Out for delivery',
 30,'2026-06-06T09:00:00+05:30','Pune local hub','Courier marked the package out for delivery',
 '3333333333333333333333333333333333333333333333333333333333333333',
 '{"provider":"manual_demo","status":"Out for delivery"}'),
('72000000-0000-0000-0000-000000000004','10000000-0000-0000-0000-000000000001',
 '71000000-0000-0000-0000-000000000001','DEMO-EVENT-004','DELIVERED','Delivered',
 50,'2026-06-06T16:45:00+05:30','Pune','Recipient confirmed delivery',
 '4444444444444444444444444444444444444444444444444444444444444444',
 '{"provider":"manual_demo","status":"Delivered"}');

INSERT INTO delivery.proofs_of_delivery
(id, organisation_id, shipment_id, proof_type, object_key, object_version_id, sha256,
 recipient_name, delivered_at, verified_at) VALUES
('73000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001',
 '71000000-0000-0000-0000-000000000001','PROVIDER_DOCUMENT',
 'demo/delivery/pod/CSE-2026-001.pdf','demo-version-1',
 '5555555555555555555555555555555555555555555555555555555555555555',
 'Aisha Khan','2026-06-06T16:45:00+05:30',now());

INSERT INTO audit.audit_events
(id, organisation_id, case_id, actor_type, actor_id, actor_role_snapshot, action, resource_type,
 resource_id, previous_state, new_state, reason, source, correlation_id, request_id, occurred_at) VALUES
('80000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001',
 '40000000-0000-0000-0000-000000000001','INTERNAL','20000000-0000-0000-0000-000000000005',
 '["HR_CASE_OFFICER"]','CASE_CREATED','SEPARATION_CASE','40000000-0000-0000-0000-000000000001',
 NULL,'{"status":"ACTIVE"}','Demo case seeded for local validation','USER',
 '90000000-0000-0000-0000-000000000001','90000000-0000-0000-0000-000000000011',now()),
('80000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000001',
 '40000000-0000-0000-0000-000000000001','INTEGRATION',NULL,
 '["WORKER"]','SHIPMENT_STATUS_CHANGED','SHIPMENT','71000000-0000-0000-0000-000000000001',
 '{"canonical_status":"OUT_FOR_DELIVERY"}','{"canonical_status":"DELIVERED"}',
 'Demo delivery event seeded for local validation','INTEGRATION',
 '90000000-0000-0000-0000-000000000002','90000000-0000-0000-0000-000000000012',now());

INSERT INTO platform.outbox_events
(id, organisation_id, event_type, aggregate_type, aggregate_id, idempotency_key, payload, status,
 published_at) VALUES
('81000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001',
 'case.created','SEPARATION_CASE','40000000-0000-0000-0000-000000000001',
 'demo-case-created-CSE-2026-001','{"case_number":"CSE-2026-001"}','PUBLISHED',now()),
('81000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000001',
 'shipment.status_changed','SHIPMENT','71000000-0000-0000-0000-000000000001',
 'demo-shipment-delivered-CSE-2026-001','{"canonical_status":"DELIVERED"}','PUBLISHED',now());

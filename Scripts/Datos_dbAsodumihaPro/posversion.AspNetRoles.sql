-- Datos de [posversion].[AspNetRoles] de dbAsodumihaPro (5 filas), generado 2026-10-11
-- Multiples filas por INSERT (lotes de 1000). Ejecutar en una tabla vacia: duplicados fallan por llave.

INSERT INTO AsodumihaPro.pos.ServicioIconos (IdServicio, Icono, ColorHex, UpdatedAt) VALUES 
    (1, '🚗', '#0f8b8d', '2026-05-14 16:32:11.860'),
    (2, '🛢️', '#d97706', '2026-05-14 16:32:11.860'),
    (3, '🔎', '#2563eb', '2026-05-14 16:32:11.860'),    
    (4, '🧽', '#7c3aed', '2026-05-14 16:32:11.860'),
    (5, '⚙️', '#475569', '2026-05-14 16:32:11.860'),
    (6, '💨', '#0284c7', '2026-05-14 16:32:11.860'),
    (7, '🚿', '#059669', '2026-05-14 16:32:11.860'),
    (8, '🧰', '#b45309', '2026-05-14 16:32:11.860');
 
insert into asodumihaPro.pos.AspNetUsers values ('3587fda0-5c02-4800-bbc8-ce8bfc6b639d', 'posadmin@local' 1, 'AOfobTG6IqMikNE4P/iOvshhphbbyM80ORv2RrBHA6DEzKAFZ4ksyaXOJpFQCBtpKQ==', '9a92071b-c6b7-44a1-b737-5f20a1c21c12', '', 0,	0, '2026-05-23 20:34:10.547', 1, 0, 'posadmin@local')
insert into asodumihaPro.pos.AspNetUsers values ('8af3f07e-ea4a-424c-9889-bc4f73dec565', 'calcantara@am.com', 1, 'AJ3rBMU2MqnGENKB4i/Jf95/xiYCzv/bn9eIPgFAldTdPK0DB8XaNkzZC3qDaBJXyA==', '1a5f2a75-c7c1-43d8-bdb8-6fb7550f044a', '', 0, 0, '2026-05-23 20:33:55.430', 1, 0,	'calcantara@am.com')
insert into asodumihaPro.pos.AspNetUsers values ('c8a3f3fd-6294-4533-bbcd-bdfb4a84a1ce', 'superadmin@local', 1, 'AOuoKPaZ6rYV99VRq8X+gNyiu4bmh6VRuT/mrhJsftQMR64L1JqwsvvCDjyw5UTBVg==', '93bd0f2a-a396-421a-922d-838f8eb5ddbb', '', 0, 0 '', 1, 0, 'superadmin@local')
insert into asodumihaPro.pos.AspNetUsers values ('e1a3c254-99bc-403f-b567-0190f08f638a', 'jroa@local', 1, 'AFjZ0aqpCdVm5+K8FUlykZFV9XWBYUxQynO1W2IcEYNXXnNZ2MWrVcKXaH4q+jlRuA==', '8b434c46-d880-4bc4-afbc-bc688cf8291d', '', 0, 0 '2026-05-23 20:34:56.910', 1, 0	'jroa@local')

INSERT INTO AsodumihaPro.pos.AspNetRoles values ('1455b9d4-fcef-4cb2-8db3-cbab06e03cb3', 'Administrador')
INSERT INTO AsodumihaPro.pos.AspNetRoles values ('eb238048-266a-495f-927f-70b788486d8c', 'CajeroCombustible')
INSERT INTO AsodumihaPro.pos.AspNetRoles values ('fb77a2dc-e81c-42ff-9ca1-39a2ceea3ab6', 'CajeroRampa')
INSERT INTO AsodumihaPro.pos.AspNetRoles values ('90e739c9-3e9a-4bef-bfae-f341184b354a', 'POS')
INSERT INTO AsodumihaPro.pos.AspNetRoles values ('b5c77d5e-b93f-46da-bfcf-9fedf0d6584c', 'SuperAdministrador')

INSERT INTO AsodumihaPro.pos.AspNetUserRoles values ('3587fda0-5c02-4800-bbc8-ce8bfc6b639d', '1455b9d4-fcef-4cb2-8db3-cbab06e03cb3')
INSERT INTO AsodumihaPro.pos.AspNetUserRoles values ('3587fda0-5c02-4800-bbc8-ce8bfc6b639d', '90e739c9-3e9a-4bef-bfae-f341184b354a')
INSERT INTO AsodumihaPro.pos.AspNetUserRoles values ('c8a3f3fd-6294-4533-bbcd-bdfb4a84a1ce', 'b5c77d5e-b93f-46da-bfcf-9fedf0d6584c')
INSERT INTO AsodumihaPro.pos.AspNetUserRoles values ('e1a3c254-99bc-403f-b567-0190f08f638a', 'eb238048-266a-495f-927f-70b788486d8c')
INSERT INTO AsodumihaPro.pos.AspNetUserRoles values ('8af3f07e-ea4a-424c-9889-bc4f73dec565', 'fb77a2dc-e81c-42ff-9ca1-39a2ceea3ab6')

insert into AsodumihaPro.posversion.AspNetUsers values ('05963bd9-4293-4825-9665-10460d075ce4', 'calcantara', 'CALCANTARA', 'cajero.rampa@posversion.local', 'CAJERO.RAMPA@POSVERSION.LOCAL', 1, 'AQAAAAIAAYagAAAAECy98aOs+5PfQhOREnWmM983eKpUE3/H6Fbl35+5XD032+abrFrrGrCR3RTxgAXy/w==', 'MRAKZTHLBO6SRXKNE7FLFVSYTQXRIHGI', '3c060807-98d5-4c1e-a4e7-8882dca05b80', '', 0, 0, '', 1, 0, '')
insert into AsodumihaPro.posversion.AspNetUsers values ('1bf96a03-70d8-4a68-8786-ce49bbe5678f', 'cja', 'CJA', 'superadmin@posversion.local', 'SUPERADMIN@POSVERSION.LOCAL', 1, 'AQAAAAIAAYagAAAAEGrTV3l3aml9xHM+jZda8ADj8RHDZivwI3v08qbZjKpfNmOgSlaI0kSujwrqF+bzJw==', 'HUJIHQ4OUR2M2OVD4BB7WS7MJA7JQWEN', '9b9e6af6-4302-4532-8605-8f2957941f94', '', 0, 0, '', 1, '0', '')
insert into AsodumihaPro.posversion.AspNetUsers values ('67a9e7aa-4446-46ec-b2ac-5b713df1d8eb', 'jroacombustible', 'JROACOMBUSTIBLE', 'roar.juan@gmail.com', 'ROAR.JUAN@GMAIL.COM', 1, 'AQAAAAIAAYagAAAAEHi/f+mUA5X+gHJJDBxFiNf+uTXLGxqK9pAMGUFxoDE1+dr7fnh7s3Mj5kr8xrgWyg==', 'GBBN3IC2BEHDDDZZ4N75U3X3JF2EYFBI', 'a699e2db-bae3-4222-b835-d22261052138', '', 0, 0, '2026-05-26 20:50:29.5877975 +00:00', 1, 0, '')
insert into AsodumihaPro.posversion.AspNetUsers values ('683e0005-b75f-4e7d-ac22-28473201dbba', 'jroadmin', 'JROADMIN', 'roar.juan@gmail.com', 'ROAR.JUAN@GMAIL.COM', 1,	'AQAAAAIAAYagAAAAENfMTBnbZpr8T7PgDUjNAwEbkRKdOtA2DICbdgAIDmCWwxdbOMYFnd/rbAH2ymDg0g==', 'IBQAKGENCFDBPLPW6S4WSSM3Q6US3YGA', 'd4f873d4-57a9-4462-bbb6-3faea06814e5', '', 0, 0, '2026-05-29 20:56:04.6785832 +00:00', 1, 0, '')
insert into AsodumihaPro.posversion.AspNetUsers values ('8240d12a-6a97-47b8-8940-87910d08bbec', 'jroaadmin', 'JROAADMIN', 'roar.juan@gmail.com', 'ROAR.JUAN@GMAIL.COM', 1, 'AQAAAAIAAYagAAAAEHYAkSqhIAo9Dk2GD4Xr637eHJD6hhkvHsUxKwl9z7rEf28G09DAWHIM09PnMm3OkQ==', 'L7LYU42MEXC2TTM6WEQFI5HCRVC346Y2', 'f3595f62-439d-455b-b8b7-39d49c16ba22', '', 0, 0, '2026-05-29 21:10:23.7453919 +00:00', 1, 0, '')
insert into AsodumihaPro.posversion.AspNetUsers values ('f062d4dd-02e9-4757-9fba-689d3900d6a3', 'jroa', 'JROA', 'roar.juan@gmail.com', 'ROAR.JUAN@GMAIL.COM', 1, 'AQAAAAIAAYagAAAAEMkrNpL7igc5MBMiroE0lj1+ZTTmB2PqTVBEErVqC3p97qdT13zFgnxqvFlheDXA4A==', 'C343RJMDXDUQEG5DCB2QBOFRRTW7VHWW', '77bae688-728d-4054-bbc9-c2b44f476593', '', 0, 0, '2026-05-26 04:15:25.9257837 +00:00', 1, 0, '')

INSERT INTO [posversion].[AspNetRoles] ([Id], [Name], [NormalizedName], [ConcurrencyStamp]) VALUES
    (N'39fe4ae7-e4a9-4d01-983a-aca4fb68d846', N'CajeroCombustible', N'CAJEROCOMBUSTIBLE', N'f6d473a0-a6c2-42e9-833f-0944efbf92bd'),
    (N'4b2e6866-b56e-424d-8538-3dbea34cad9', N'SuperAdministrador', N'SUPERADMINISTRADOR', N'80d8bc38-4f4e-4fbf-9ab6-dbf06c62ddd5'),
    (N'529f4a16-fa96-46a1-b21a-571662d2d3c5', N'Administrador', N'ADMINISTRADOR', N'9aa935b3-6b03-4259-ab2e-b75784c1dcbb'),
    (N'e6e27ff4-8277-46b7-9ff0-4e3ecbf44213', N'Cajero', N'CAJERO', N'59ef9d21-ea93-4696-8df1-bf0f853ca7e6'),
    (N'e7aee712-416d-4b37-9989-5776bd33fa0b', N'CajeroRampa', N'CAJERORAMPA', N'bad79240-40b0-4d10-b5c2-dcce389fd714');
GO

insert into asodumihaPro.posversion.AspNetUserRoles values ('67a9e7aa-4446-46ec-b2ac-5b713df1d8eb', '39fe4ae7-e4a9-4d01-983a-aca4fb68d846')
insert into asodumihaPro.posversion.AspNetUserRoles values ('05963bd9-4293-4825-9665-10460d075ce4', '4b2e6866-b56e-424d-8538-3dbfea34cad9')
insert into asodumihaPro.posversion.AspNetUserRoles values ('1bf96a03-70d8-4a68-8786-ce49bbe5678f', '4b2e6866-b56e-424d-8538-3dbfea34cad9')
insert into asodumihaPro.posversion.AspNetUserRoles values ('683e0005-b75f-4e7d-ac22-28473201dbba', '4b2e6866-b56e-424d-8538-3dbfea34cad9')
insert into asodumihaPro.posversion.AspNetUserRoles values ('8240d12a-6a97-47b8-8940-87910d08bbec', '529f4a16-fa96-46a1-b21a-571662d2d3c5')
insert into asodumihaPro.posversion.AspNetUserRoles values ('05963bd9-4293-4825-9665-10460d075ce4', 'e7aee712-416d-4b37-9989-5776bd33fa0b')
insert into asodumihaPro.posversion.AspNetUserRoles values ('f062d4dd-02e9-4757-9fba-689d3900d6a3', 'e7aee712-416d-4b37-9989-5776bd33fa0b')

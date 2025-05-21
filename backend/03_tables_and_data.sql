set search_path to public, auth;

/*************************************************************
  Table Tricounts
 *************************************************************/

drop table if exists tricounts;
 
create table tricounts
(
    id              serial primary key,
    title           varchar(256) not null,
    description     varchar(512) null,
    created_at      date not null,
    creator         int not null    
);

insert into tricounts (id, title, description, created_at, creator) 
values (1, 'Sejour Chamonix','Petite vacance',                  '2024-08-10T20:21:01', 4),
    (2, 'Resto badminton', null,
        '2024-10-10T19:25:10', 1),
    (3, 'Loyer', null, '2025-01-01',
     5),
    (4, 'Vacances', 'A la mer du nord', '2024-10-10T19:31:09', 1);

/*select setVal('tricounts_id_seq', (select max(id)
                                   from tricounts));*/


drop table if exists participants;

create table participants
(
    tricount_id int,
    user_id int,
    foreign key (tricount_id) references tricounts(id),
    foreign key (user_id) references users(id)
);

insert into participants (tricount_id, user_id)
values (4,2),
       (4,1),
       (4,4),
       (4,3),
       (2,2),
       (2,1),
       (1,1),
       (1,2),
       (1,3),
       (1,4),
       (1,5);

drop table if exists operations;

create table operations
(
    id              serial primary key ,
    title           varchar(256) not null,
    amount          float not null,
    operation_date  date not null,
    initiator       int not null,
    created_at      date not null,
    tricount_id     int not null,
    foreign key (initiator) references users(id),
    foreign key (tricount_id) references tricounts(id)

);

insert into operations (id,title, amount, operation_date, initiator, created_at, tricount_id) 
values (1, 'Colruyt', 100, '2024-10-13', 2, '2024-10-13T19:09:18', 1),
       (2, 'Plein essence', 75, '2024-10-13', 1, '2024-10-13T20:10:41', 1),
       (3, 'Grosses courses LIDL', 212.47, '2024-10-13', 3, '2024-10-13T21:23:49'),
       (4, 'Apéros', 31.897456217, '2024-10-13', 1, '2024-10-13T23:51:20', 1),
       (5, 'Boucherie', 25.5, '2024-10-26', 2, '2024-10-26T09:59:56', 1),
       (6, 'Loterie', 35, '2024-10-26', 1, '2024-10-26T10:02:24', 1),
       (7, 'Chalet', 800, '2024-08-11', 4, '2024-08-11T10:02:54', 1),
       (8, 'Telepherique', 300, '2024-08-12', 3, '2024-08-12T09:40:21', 1);

/*select setVal('operations_id_seq', (select max(id)
                                    from operations));*/

drop table if exists repartitions;

create table repartitions
(
    user_id         int not null,
    operation_id   int not null,
    weight          int not null,
    foreign key (user_id)       references users(id),
    foreign key (operation_id) references operations(id)
);

insert into repartitions (user_id, operation_id, weight) 
values (1, 1, 1),
       (2,1,1),
       (1,2,1),
       (2,2,1),
       (1,3,2),
       (2,3,1),
       (3,3,1),
       (1,4,1),
       (2,4,2),
       (3,4,3),
       (1,5,2),
       (2,5,1),
       (3,5,1),
       (1,6,1),
       (3,6,1),
       (1, 7, 1),
       (2, 7, 1),
       (3, 7, 1),
       (4, 7, 1),
       (5, 7, 1),
       (3, 8, 1),
       (4, 8, 1),
       (5, 8, 0);

       
       
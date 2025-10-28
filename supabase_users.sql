-- Crear tabla usuarios en Supabase (Postgres)
create table if not exists public.usuarios (
  id_usuario text primary key,
  nombre text not null,
  apellido text not null,
  correo_electronico text unique not null,
  contrasena text not null, -- MD5 en hex
  foto text -- URL opcional
);

-- Inserciones de ejemplo (contraseña en texto plano indicada en comentario)
insert into public.usuarios (id_usuario, nombre, apellido, correo_electronico, contrasena, foto) values
('1001','Cristian','García','ana@example.com', md5('pass123'), null),
('1002','Dano','Ancho','luis@example.com', md5('pass123'), null),
('1003','Brayan','Fabricio','maria@example.com', md5('pass123'), null),
('1004','Jorge','Poto','carlos@example.com', md5('pass123'), null),
('1005','Felipe','Crucks','lucia@example.com', md5('pass123'), null),
('1006','Jorge','Ramos','jorge@example.com', md5('pass123'), null),
('1007','Sofía','Silva','sofia@example.com', md5('pass123'), null),
('1008','Pedro','Romero','pedro@example.com', md5('pass123'), null),
('1009','Elena','Castro','elena@example.com', md5('pass123'), null),
('1010','Diego','Mendoza','diego@example.com', md5('pass123'), null)
on conflict (id_usuario) do nothing;

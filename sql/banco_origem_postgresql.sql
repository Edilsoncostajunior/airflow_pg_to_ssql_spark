-- Criar o banco de dados da aplicação
SELECT 'CREATE DATABASE projetossismigration'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'projetossismigration')\gexec

-- Conectar ao banco da aplicação
\c projetossismigration

CREATE TABLE Tecnico (
    ID_Tecnico    SERIAL,
    Nome          VARCHAR(50) NOT NULL,
    Email         VARCHAR(50) NOT NULL,
    Especialidade VARCHAR(50) NOT NULL,
    CONSTRAINT pk_id_tecnico PRIMARY KEY (ID_Tecnico)
);

CREATE TABLE Departamento (
    ID_Departamento  SERIAL,
    Nome             VARCHAR(50) NOT NULL,
    Descricao        TEXT        NOT NULL,
    Sigla            VARCHAR(10) NOT NULL,
    NomeResponsavel  VARCHAR(50) NOT NULL,
    Andar            INT         NOT NULL,
    NumeroCorredor   INT         NOT NULL,
    Email            VARCHAR(50) NOT NULL,
    CONSTRAINT pk_id_departamento PRIMARY KEY (ID_Departamento)
);

CREATE TABLE Tipo_Equipamento (
    ID_Tipo_Equipamento SERIAL,
    Nome_Tipo           VARCHAR(50) NOT NULL,
    CONSTRAINT pk_id_tipo_equipamento PRIMARY KEY (ID_Tipo_Equipamento)
);

CREATE TABLE Tipo_Mobiliario (
    ID_Tipo_Movel SERIAL,
    Nome_Tipo     VARCHAR(30) NOT NULL,
    CONSTRAINT pk_id_tipo_movel PRIMARY KEY (ID_Tipo_Movel)
);

CREATE TABLE Tipo_Software (
    ID_Tipo_software SERIAL,
    Nome             VARCHAR(50) NOT NULL,
    Data_Inicio      DATE        NOT NULL,
    Data_Expiracao   DATE        NOT NULL,
    CONSTRAINT pk_id_tipo_software PRIMARY KEY (ID_Tipo_software)
);

CREATE TABLE Laboratorio (
    Referencia            VARCHAR(20)   NOT NULL,
    ID_Departamento       INT           NOT NULL,
    ID_Tecnico            INT           NOT NULL,
    Nome                  VARCHAR(50)   NOT NULL,
    Andar                 INT           NOT NULL,
    NumeroCorredor        INT           NOT NULL,
    Capacidade            INT           NOT NULL,
    Quantidade_Bancadas   INT           NOT NULL,
    Suporte_multimidia    BOOLEAN       NOT NULL,
    Data_Criacao          DATE          NOT NULL,
    Avaliacao_MediaAlunos DECIMAL(4,2),
    Valor_construcao      DECIMAL(15,2) NOT NULL,
    Centro                VARCHAR(50)   NOT NULL,
    CONSTRAINT pk_referencia   PRIMARY KEY (Referencia),
    CONSTRAINT fk_tecnico      FOREIGN KEY (ID_Tecnico)      REFERENCES Tecnico(ID_Tecnico),
    CONSTRAINT fk_departamento FOREIGN KEY (ID_Departamento) REFERENCES Departamento(ID_Departamento)
);

CREATE TABLE Equipamento (
    ID_Equipamento        SERIAL,
    Referencia_Lab        VARCHAR(20) NOT NULL,
    Nome                  VARCHAR(50) NOT NULL,
    ID_Tipo_Equipamento   INT         NOT NULL,
    Fabricante            VARCHAR(50) NOT NULL,
    Descricao_Equipamento TEXT        NOT NULL,
    Status                VARCHAR(20) NOT NULL,
    CONSTRAINT pk_id_equipamento  PRIMARY KEY (ID_Equipamento),
    CONSTRAINT fk_referenciaLab   FOREIGN KEY (Referencia_Lab)      REFERENCES Laboratorio(Referencia),
    CONSTRAINT fk_tipoEquipamento FOREIGN KEY (ID_Tipo_Equipamento) REFERENCES Tipo_Equipamento(ID_Tipo_Equipamento)
);

CREATE TABLE Mobiliario (
    ID_Movel                        SERIAL,
    ID_Tipo_Movel                   INT         NOT NULL,
    Referencia_Lab                  VARCHAR(20) NOT NULL,
    Nome                            VARCHAR(50) NOT NULL,
    Registro_Material_De_Fabricacao VARCHAR(50) NOT NULL,
    Situacao                        VARCHAR(50) NOT NULL,
    CONSTRAINT pk_id_movel  PRIMARY KEY (ID_Movel),
    CONSTRAINT fk_tipoMovel FOREIGN KEY (ID_Tipo_Movel)  REFERENCES Tipo_Mobiliario(ID_Tipo_Movel),
    CONSTRAINT fk_ref_Lab   FOREIGN KEY (Referencia_Lab) REFERENCES Laboratorio(Referencia)
);

CREATE TABLE Professor (
    ID_Professor          SERIAL,
    Referencia_Lab        VARCHAR(20)  NOT NULL,
    Nome                  VARCHAR(50)  NOT NULL,
    Email                 VARCHAR(100) NOT NULL,
    Departamento_Do_Curso VARCHAR(50)  NOT NULL,
    CONSTRAINT pk_id_professor PRIMARY KEY (ID_Professor),
    CONSTRAINT fk_Lab          FOREIGN KEY (Referencia_Lab) REFERENCES Laboratorio(Referencia)
);

CREATE TABLE Recurso (
    ID_Recurso     SERIAL,
    Referencia_Lab VARCHAR(20)   NOT NULL,
    Nome           VARCHAR(50)   NOT NULL,
    Descricao      TEXT          NOT NULL,
    Custo          DECIMAL(10,2) NOT NULL,
    Quantidade     INT           NOT NULL,
    Fornecedor     VARCHAR(50)   NOT NULL,
    Status         VARCHAR(50)   NOT NULL,
    CONSTRAINT pk_id_recurso PRIMARY KEY (ID_Recurso),
    CONSTRAINT fk_Lab        FOREIGN KEY (Referencia_Lab) REFERENCES Laboratorio(Referencia)
);

CREATE TABLE Solicitacao (
    ID_Solicitacao     SERIAL,
    ID_Professor       INT          NOT NULL,
    Titulo_Solicitacao VARCHAR(100) NOT NULL,
    Descricao_Geral    TEXT         NOT NULL,
    Data_Criacao       DATE         NOT NULL,
    Data_Conclusao     DATE,
    Status             VARCHAR(20)  NOT NULL,
    CONSTRAINT pk_id_solicitacao PRIMARY KEY (ID_Solicitacao),
    CONSTRAINT fk_professor      FOREIGN KEY (ID_Professor) REFERENCES Professor(ID_Professor)
);

CREATE TABLE Solicitacao_Equipamento (
    ID_Equipamento       INT  NOT NULL,
    ID_Solicitacao       INT  NOT NULL,
    Descricao_Individual TEXT NOT NULL,
    CONSTRAINT pk_solicitacao_equipamento PRIMARY KEY (ID_Equipamento, ID_Solicitacao),
    CONSTRAINT fk_equipamento             FOREIGN KEY (ID_Equipamento) REFERENCES Equipamento(ID_Equipamento),
    CONSTRAINT fk_solicitacao             FOREIGN KEY (ID_Solicitacao) REFERENCES Solicitacao(ID_Solicitacao)
);

CREATE TABLE Recurso_Digital (
    ID_Recurso_Digital INT         NOT NULL,
    ID_Tipo_Software   INT         NOT NULL,
    Versao_do_Software VARCHAR(20) NOT NULL,
    Compatibilidade    VARCHAR(70) NOT NULL,
    CONSTRAINT pk_id_recurso_digital PRIMARY KEY (ID_Recurso_Digital),
    CONSTRAINT fk_recurso            FOREIGN KEY (ID_Recurso_Digital) REFERENCES Recurso(ID_Recurso),
    CONSTRAINT fk_id_tipo_software   FOREIGN KEY (ID_Tipo_Software)   REFERENCES Tipo_Software(ID_Tipo_software)
);

CREATE TABLE Recurso_Fisico (
    ID_Recurso_Fisico INT           NOT NULL,
    Peso              DECIMAL(10,2) NOT NULL,
    Dimensoes         VARCHAR(20)   NOT NULL,
    Data_Aquisicao    DATE          NOT NULL,
    CONSTRAINT pk_id_recurso_fisico PRIMARY KEY (ID_Recurso_Fisico),
    CONSTRAINT fk_id_recurso        FOREIGN KEY (ID_Recurso_Fisico) REFERENCES Recurso(ID_Recurso)
);

CREATE OR REPLACE PROCEDURE sp_insert_bancada(
    p_referencia_lab VARCHAR,
    p_nome VARCHAR,
    p_registro VARCHAR
)
LANGUAGE plpgsql
AS $proc$
BEGIN
    INSERT INTO Mobiliario (ID_Tipo_Movel, Referencia_Lab, Nome, Registro_Material_De_Fabricacao, Situacao)
    VALUES (1, p_referencia_lab, p_nome, p_registro, 'Em uso');

    UPDATE Laboratorio
    SET Quantidade_Bancadas = Quantidade_Bancadas + 1
    WHERE Referencia = p_referencia_lab;
END;
$proc$;

INSERT INTO Tecnico (Nome, Email, Especialidade) VALUES
('Carlos Silva', 'carlos.silva@exemplo.com', 'Eletronica'),
('Ana Oliveira', 'ana.oliveira@exemplo.com', 'Informatica'),
('Joao Pereira', 'joao.pereira@exemplo.com', 'Manutencao de equipamentos'),
('Pedro Santos', 'pedro.santos@exemplo.com', 'Tecnologia de Software');

INSERT INTO Departamento (Nome, Descricao, Sigla, NomeResponsavel, Andar, NumeroCorredor, Email) VALUES
('Departamento de Fisica',      'Ensino e pesquisa na area de fisica',      'DF', 'Joao Pereira', 3, 12, 'fisica@exemplo.com'),
('Departamento de Informatica', 'Ensino e pesquisa na area de informatica', 'DI', 'Maria Gomes',  2,  8, 'informatica@exemplo.com');

INSERT INTO Laboratorio (Referencia, ID_Departamento, ID_Tecnico, Nome, Andar, NumeroCorredor, Capacidade, Quantidade_Bancadas, Suporte_multimidia, Data_Criacao, Avaliacao_MediaAlunos, Valor_construcao, Centro) VALUES
('LAB001', 1, 4, 'Laboratorio de Fisica Avancada',      3, 12, 30, 0, TRUE,  '2020-02-15', 4.5, 50000.00, 'CCT'),
('LAB002', 2, 3, 'Laboratorio de Informatica',          2,  8, 25, 0, TRUE,  '2021-05-10', 4.8, 30000.00, 'CIAC'),
('LAB003', 1, 3, 'Laboratorio de Fisica Computacional', 3, 15, 20, 0, FALSE, '2001-03-12', 4.2, 35000.00, 'CIAC');

INSERT INTO Tipo_Equipamento (Nome_Tipo) VALUES
('Computador'),
('Projetor');

INSERT INTO Equipamento (Referencia_Lab, Nome, ID_Tipo_Equipamento, Fabricante, Descricao_Equipamento, Status) VALUES
('LAB003', 'Computador',            1, 'HP',               'Computador de alto desempenho', 'Em uso'),
('LAB003', 'Computador',            1, 'HP',               'Computador de alto desempenho', 'Em uso'),
('LAB003', 'Computador',            1, 'HP',               'Computador de alto desempenho', 'Em uso'),
('LAB003', 'Computador',            1, 'HP',               'Computador de alto desempenho', 'Em uso'),
('LAB003', 'Computador',            1, 'HP',               'Computador de alto desempenho', 'Em uso'),
('LAB003', 'Computador',            1, 'HP',               'Computador de alto desempenho', 'Em uso'),
('LAB003', 'Computador',            1, 'HP',               'Computador de alto desempenho', 'Em uso'),
('LAB003', 'Computador',            1, 'HP',               'Computador de alto desempenho', 'Em uso'),
('LAB003', 'Computador',            1, 'HP',               'Computador de alto desempenho', 'Em uso'),
('LAB003', 'Computador',            1, 'HP',               'Computador de alto desempenho', 'Em uso'),
('LAB003', 'Computador',            1, 'HP',               'Computador de alto desempenho', 'Em uso'),
('LAB001', 'Projetor',              2, 'Epson',            'Projetor multimidia',           'Em manutencao'),
('LAB001', 'Projetor 3D ventoinha', 2, 'StarK Industries', 'Projetor multimidia 3D',        'Disponivel');

INSERT INTO Tipo_Mobiliario (Nome_Tipo) VALUES
('Bancada'),
('Cadeira');

INSERT INTO Mobiliario (ID_Tipo_Movel, Referencia_Lab, Nome, Registro_Material_De_Fabricacao, Situacao) VALUES
(2, 'LAB003', 'Cadeira de escritorio', 'XYZ789', 'Em uso');

CALL sp_insert_bancada('LAB003', 'Bancada de Madeira', 'ABC123');
CALL sp_insert_bancada('LAB003', 'Bancada de Madeira', 'ABC123');
CALL sp_insert_bancada('LAB003', 'Bancada de Madeira', 'ABC123');
CALL sp_insert_bancada('LAB003', 'Bancada de Madeira', 'ABC123');
CALL sp_insert_bancada('LAB003', 'Bancada de Madeira', 'ABC123');
CALL sp_insert_bancada('LAB003', 'Bancada de Madeira', 'ABC123');
CALL sp_insert_bancada('LAB003', 'Bancada de Madeira', 'ABC123');
CALL sp_insert_bancada('LAB003', 'Bancada de Madeira', 'ABC123');
CALL sp_insert_bancada('LAB003', 'Bancada de Madeira', 'ABC123');
CALL sp_insert_bancada('LAB003', 'Bancada de Madeira', 'ABC123');
CALL sp_insert_bancada('LAB003', 'Bancada de Madeira', 'ABC123');

INSERT INTO Professor (Referencia_Lab, Nome, Email, Departamento_Do_Curso) VALUES
('LAB001', 'Paulo Costa',  'paulo.costa@exemplo.com',  'Fisica'),
('LAB002', 'Marina Souza', 'marina.souza@exemplo.com', 'Informatica');

INSERT INTO Solicitacao (ID_Professor, Titulo_Solicitacao, Descricao_Geral, Data_Criacao, Data_Conclusao, Status) VALUES
(1, 'Solicitacao de manutencao de computador', 'Um computador do laboratorio esta apresentando defeitos', '2023-10-01', NULL,         'Aberto'),
(1, 'Solicitacao de manutencao do projetor',   'O projetor do laboratorio esta apresentando defeitos',    '2023-10-01', NULL,         'Aberto'),
(2, 'Aquisicao de novos computadores',         'O laboratorio precisa de novos computadores',             '2023-09-15', '2023-09-20', 'Concluido'),
(2, 'Aquisicao de novos servidores',           'O laboratorio precisa de novos servidores',               '2023-04-05', NULL,         'Aberto'),
(2, 'Aquisicao de novos monitores',            'O laboratorio precisa de novos monitores',                '2023-03-11', NULL,         'Aberto'),
(2, 'Aquisicao de novos servidores 2',         'Instalar servidor Linux principal do laboratorio',        '2023-11-01', NULL,         'Aberto'),
(2, 'Aquisicao de novos servidores 3',         'Instalar servidor Linux reserva do laboratorio',          '2023-11-01', NULL,         'Aberto'),
(2, 'Aquisicao de novos servidores 4',         'Instalar servidor Linux de backup do laboratorio',        '2023-11-01', NULL,         'Aberto');

INSERT INTO Solicitacao_Equipamento (ID_Equipamento, ID_Solicitacao, Descricao_Individual) VALUES
(1, 1, 'Computador solicitado para substituicao'),
(2, 2, 'Projetor precisa de manutencao');

INSERT INTO Tipo_Software (Nome, Data_Inicio, Data_Expiracao) VALUES
('Sistema operacional', '2023-01-01', '2026-01-01'),
('Editor de documentos','2023-02-15', '2027-02-15');

INSERT INTO Recurso (Referencia_Lab, Nome, Descricao, Custo, Quantidade, Fornecedor, Status) VALUES
('LAB001', 'Cadeira', 'Cadeira de escritorio', 150.00, 10, 'Moveis Ltda', 'Em uso'),
('LAB002', 'Linux',   'Linux ubuntu',          200.00,  5, 'OpenSR',      'Em uso'),
('LAB001', 'Linux',   'Linux Mint',            200.00,  5, 'OpenSR',      'Em uso');

INSERT INTO Recurso_Digital (ID_Recurso_Digital, ID_Tipo_Software, Versao_do_Software, Compatibilidade) VALUES
(2, 1, 'Ubuntu 23.04', 'Compativel com servidores Linux'),
(3, 1, 'Mint 23.04',   'Compativel com servidores Linux');

INSERT INTO Recurso_Fisico (ID_Recurso_Fisico, Peso, Dimensoes, Data_Aquisicao) VALUES
(1, 8.3, '40x25x20', '2023-06-10');

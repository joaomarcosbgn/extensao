-- E9 Imóveis | Projeto de extensão | MySQL 8.0.16+
-- Fonte: Base de conhecimento do chatbot E9 Imóveis, 23/11/2026.
-- Banco independente; não apaga dados existentes. NULL = informação desconhecida.
CREATE DATABASE IF NOT EXISTS e9_imoveis CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE e9_imoveis;
CREATE TABLE IF NOT EXISTS corretor (
 id INT PRIMARY KEY AUTO_INCREMENT, nome_comercial VARCHAR(150) NOT NULL UNIQUE, nome VARCHAR(150), creci VARCHAR(30), tempo_atuacao INT, whatsapp VARCHAR(25), instagram VARCHAR(100), posicionamento TEXT, regioes_atendidas TEXT, email VARCHAR(150), horario_atendimento VARCHAR(150), site VARCHAR(500), empresa_representada VARCHAR(150)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS imoveis (
 id INT PRIMARY KEY AUTO_INCREMENT, corretor_id INT NOT NULL, codigo VARCHAR(30) NOT NULL UNIQUE, titulo VARCHAR(180) NOT NULL, tipo ENUM('casa','apartamento') NOT NULL, bairro VARCHAR(100), cidade VARCHAR(100) NOT NULL, estado CHAR(2) DEFAULT 'CE', condominio VARCHAR(150), preco DECIMAL(14,2), preco_confirmado BOOLEAN NOT NULL DEFAULT FALSE, area_m2 DECIMAL(10,2), quartos INT UNSIGNED, suites INT UNSIGNED, vagas INT UNSIGNED, banheiros INT UNSIGNED, valor_condominio DECIMAL(12,2), valor_iptu DECIMAL(12,2), estagio_obra VARCHAR(80), status ENUM('a_confirmar','disponivel','reservado','vendido','inativo') NOT NULL DEFAULT 'a_confirmar', selo VARCHAR(50), descricao TEXT, caracteristicas TEXT, aceita_financiamento BOOLEAN, aceita_permuta BOOLEAN, link_site VARCHAR(500), link_fotos VARCHAR(500), atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, FOREIGN KEY(corretor_id) REFERENCES corretor(id), CHECK(preco IS NULL OR preco > 0), CHECK(area_m2 IS NULL OR area_m2 > 0), INDEX idx_busca(tipo,cidade,status,preco)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS imagens_imovel (id INT PRIMARY KEY AUTO_INCREMENT, imovel_id INT NOT NULL, url VARCHAR(500) NOT NULL, legenda VARCHAR(180), ordem INT DEFAULT 0, FOREIGN KEY(imovel_id) REFERENCES imoveis(id) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS leads (
 id INT PRIMARY KEY AUTO_INCREMENT, nome VARCHAR(150) NOT NULL, telefone VARCHAR(25) NOT NULL, objetivo ENUM('morar','investir','segunda_residencia'), tipo_imovel VARCHAR(80), bairros_interesse TEXT, orcamento_faixa VARCHAR(80), valor_minimo DECIMAL(14,2), valor_maximo DECIMAL(14,2), forma_pagamento VARCHAR(80), quartos_min INT UNSIGNED, vagas_min INT UNSIGNED, prazo VARCHAR(80), possui_imovel_venda BOOLEAN, requisitos TEXT, estagio_obra VARCHAR(80), horario_contato VARCHAR(80), origem VARCHAR(80), temperatura ENUM('quente','morna','fria'), moradores INT UNSIGNED, possui_pets BOOLEAN, meta_investimento TEXT, prazo_investimento VARCHAR(100), uso_periodo VARCHAR(100), perfil_condominio VARCHAR(150), consentimento_lgpd BOOLEAN NOT NULL, consentimento_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP, atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, CHECK(consentimento_lgpd = TRUE), CHECK(valor_minimo IS NULL OR valor_maximo IS NULL OR valor_minimo <= valor_maximo)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS interesses (lead_id INT NOT NULL, imovel_id INT NOT NULL, criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP, PRIMARY KEY(lead_id,imovel_id), FOREIGN KEY(lead_id) REFERENCES leads(id) ON DELETE CASCADE, FOREIGN KEY(imovel_id) REFERENCES imoveis(id)) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS conversas (id BIGINT PRIMARY KEY AUTO_INCREMENT, lead_id INT NOT NULL, remetente ENUM('cliente','bot','corretor') NOT NULL, texto TEXT NOT NULL, enviado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP, FOREIGN KEY(lead_id) REFERENCES leads(id) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS visitas (id INT PRIMARY KEY AUTO_INCREMENT, lead_id INT NOT NULL, imovel_id INT NOT NULL, data_hora DATETIME NOT NULL, status ENUM('pedida','confirmada','realizada','cancelada') DEFAULT 'pedida', observacoes TEXT, horario_confirmado DATETIME GENERATED ALWAYS AS (CASE WHEN status='confirmada' THEN data_hora ELSE NULL END) STORED, UNIQUE(horario_confirmado), FOREIGN KEY(lead_id) REFERENCES leads(id) ON DELETE CASCADE, FOREIGN KEY(imovel_id) REFERENCES imoveis(id)) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS solicitacoes (id INT PRIMARY KEY AUTO_INCREMENT, lead_id INT NOT NULL, imovel_id INT, tipo ENUM('informacao','proposta','contato') NOT NULL, descricao TEXT, valor_proposta DECIMAL(14,2), status ENUM('nova','em_andamento','concluida','cancelada') DEFAULT 'nova', criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP, FOREIGN KEY(lead_id) REFERENCES leads(id) ON DELETE CASCADE, FOREIGN KEY(imovel_id) REFERENCES imoveis(id)) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS faq (id INT PRIMARY KEY AUTO_INCREMENT, codigo VARCHAR(40) NOT NULL UNIQUE, pergunta VARCHAR(500) NOT NULL, resposta TEXT NOT NULL, palavras_chave VARCHAR(500), imovel_id INT, ativa BOOLEAN DEFAULT TRUE, FOREIGN KEY(imovel_id) REFERENCES imoveis(id)) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS mensagens_modelo (situacao VARCHAR(80) PRIMARY KEY, texto TEXT NOT NULL) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS encaminhamentos (id INT PRIMARY KEY AUTO_INCREMENT, lead_id INT NOT NULL, motivo VARCHAR(200) NOT NULL, resumo TEXT, criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP, atendido_em DATETIME, FOREIGN KEY(lead_id) REFERENCES leads(id) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS regras_bot (codigo VARCHAR(60) PRIMARY KEY, instrucao TEXT NOT NULL) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS perguntas_qualificacao (ordem INT PRIMARY KEY, pergunta TEXT NOT NULL, campo VARCHAR(80) NOT NULL, obrigatoria BOOLEAN NOT NULL, opcoes TEXT) ENGINE=InnoDB;
INSERT IGNORE INTO corretor(nome_comercial,creci,tempo_atuacao,whatsapp,instagram,posicionamento,regioes_atendidas) VALUES ('E9 Imóveis','14.199',12,'(85) 99211-5050','@e9imoveis','Imóveis de médio e alto padrão em Fortaleza e Eusébio','Fortaleza (Meireles, Mucuripe) e Eusébio (Alphaville Ceará 1)');
SET @corretor = (SELECT id FROM corretor WHERE nome_comercial='E9 Imóveis');
INSERT IGNORE INTO imoveis(corretor_id,codigo,titulo,tipo,bairro,cidade,condominio,preco,preco_confirmado,area_m2,caracteristicas) VALUES
(@corretor,'E9-001','Epic Meireles','apartamento','Meireles','Fortaleza','Epic',12000000,TRUE,396,'Varanda panorâmica; vista para o mar; heliponto; piscina; jardins'),
(@corretor,'E9-002','One Mucuripe','apartamento','Mucuripe','Fortaleza',NULL,16800000,FALSE,608,'Sala ampla com piso em mármore; varanda com vista para a baía; fachada com jardim vertical'),
(@corretor,'E9-003','Mansão Alphaville Ceará 1','casa',NULL,'Eusébio','Alphaville Ceará 1',16800000,FALSE,1073,'Piscina com cascata; deck de madeira; cinema ao ar livre; paisagismo; iluminação cênica');
INSERT IGNORE INTO faq(codigo,pergunta,resposta,palavras_chave) VALUES
('preco','Qual o valor do imóvel?','Consulte o preço confirmado no catálogo. Valores e condições podem mudar; o consultor confirma.','valor, preço, quanto custa'),
('status','Está disponível?','Consulte o cadastro e confirme a disponibilidade com o consultor.','disponível, vendido, reservado'),
('visita','Posso visitar?','Qual dia e horário ficam melhores? Vou registrar a solicitação para confirmação do consultor.','visita, agendar'),
('financiamento','Aceita financiamento?','O consultor confirma as condições específicas do imóvel.','financiamento, banco'),
('permuta','Aceita permuta?','O consultor precisa avaliar a possibilidade e o imóvel oferecido.','permuta, troca'),
('taxas','Quanto é o condomínio e IPTU?','Informe somente valores cadastrados; caso contrário encaminhe ao consultor.','condomínio, IPTU'),
('obra','O imóvel está pronto?','Consulte o estágio da obra; se não informado, confirme com o consultor.','obra, pronto, planta'),
('fotos','Tem mais fotos ou vídeos?','Se houver link cadastrado, posso compartilhar; caso contrário o consultor poderá orientar.','fotos, vídeos'),
('similares','Tem imóveis parecidos?','Me conte seu objetivo, região e faixa de valor para buscar opções.','parecidos, opções'),
('documentos','Quais documentos preciso?','Em geral, documentos pessoais e comprovante de renda se houver financiamento. O consultor informa a lista exata. Não envie documentos pelo chat.','documentos, escritura'),
('compra','Como funciona a compra?','Começamos com uma conversa, seleção de imóveis, visitas e negociação, com acompanhamento da documentação até a entrega das chaves.','compra, processo'),
('responsavel','Quem é o responsável?','A E9 Imóveis atua há 12 anos em Fortaleza e Eusébio. CRECI 14.199.','corretor, CRECI'),
('horario','Qual o horário de atendimento?','O horário ainda precisa ser confirmado com o consultor.','horário'),
('regiao','Atendem outras cidades?','O catálogo contempla Fortaleza e Eusébio. Outras regiões precisam de confirmação.','cidade, região'),
('comissao','Qual a comissão ou taxa?','O consultor informa as condições aplicáveis.','comissão, taxa');
INSERT IGNORE INTO mensagens_modelo VALUES
('boas_vindas','Olá! Aqui é o assistente da E9 Imóveis, especialista em imóveis de médio e alto padrão em Fortaleza e Eusébio. Como posso ajudar?'),
('consentimento','Para te atender melhor, posso guardar seu nome, telefone e preferências de imóvel? Usamos para este atendimento. Pode ser?'),
('encaminhamento','Sua solicitação foi registrada para o consultor.'),
('visita','Solicitação de visita anotada: {imovel}, dia {data} às {hora}. Aguarde a confirmação do consultor.'),
('retorno_24h','Oi, {nome}! Ainda posso te ajudar a encontrar o imóvel ideal?'),
('retorno_7d','Oi, {nome}! Gostaria de consultar outras opções de imóveis?'),
('nao_entendi','Desculpe, não entendi bem. Pode explicar de outra forma?'),
('encerramento','Foi um prazer! A E9 Imóveis está à disposição.'),
('caro','Entendo. Qual faixa de valor você considera confortável?'),
('pensar','Claro, sem pressa. Posso enviar um resumo para você analisar?'),
('pesquisando','Perfeito! É para morar ou investir, e em qual região?'),
('desconto','Condições de negociação são tratadas diretamente com o consultor.'),
('outro_corretor','Tudo bem, agradeço o retorno. Fico à disposição.');
INSERT IGNORE INTO regras_bot VALUES
('tom','Profissional, próximo e objetivo; uma pergunta por vez.'),
('dados','Nunca inventar preço, disponibilidade, metragem ou condições. Campos nulos ou não confirmados exigem consulta ao corretor.'),
('negociacao','Não prometer aprovação de financiamento, desconto ou prazo de entrega.'),
('consentimento','Pedir autorização antes de persistir dados pessoais; sem autorização, manter atendimento informativo sem cadastro.'),
('humano','Encaminhar quando solicitado, em visitas, propostas, negociação, dúvidas jurídicas, reclamações ou após duas falhas de compreensão.'),
('quente','Prazo imediato ou até 3 meses, orçamento compatível e pagamento definido.'),
('morna','Prazo de 3 a 6 meses ou dados importantes faltando.'),
('fria','Só pesquisando ou orçamento incompatível.'),
('retorno','Retornos somente com autorização e política definida; não afirmar que houve envio sem integração efetiva.'),
('privacidade','Não solicitar CPF, dados bancários ou comprovantes pelo chat; permitir exclusão de dados.'),
('catalogo','Sugerir até três imóveis compatíveis; informar que valores e condições podem mudar.');
INSERT IGNORE INTO perguntas_qualificacao VALUES
(1,'Como posso te chamar?','nome',TRUE,NULL),(2,'Qual seu WhatsApp para contato?','telefone',TRUE,NULL),(3,'Qual o objetivo da compra?','objetivo',TRUE,'Morar; Investir; Segunda residência'),(4,'Que tipo de imóvel procura?','tipo_imovel',TRUE,'Casa; Apartamento'),(5,'Quais regiões interessam?','bairros_interesse',TRUE,'Meireles; Mucuripe; Eusébio/Alphaville; Outro'),(6,'Qual faixa de valor?','orcamento_faixa',TRUE,'Até 3 mi; 3 a 6 mi; 6 a 10 mi; 10 a 15 mi; Acima de 15 mi'),(7,'Como pretende pagar?','forma_pagamento',TRUE,'À vista; Financiamento; Permuta; Ainda não sei'),(8,'Quantos quartos ou suítes?','quartos_min',FALSE,NULL),(9,'Quantas vagas?','vagas_min',FALSE,NULL),(10,'Quando pretende fechar?','prazo',TRUE,'Imediato; Até 3 meses; 3 a 6 meses; Mais de 6 meses; Só pesquisando'),(11,'Possui imóvel para vender ou permutar?','possui_imovel_venda',FALSE,'Sim; Não'),(12,'Precisa de algum diferencial?','requisitos',FALSE,NULL),(13,'Prefere pronto ou em obra?','estagio_obra',FALSE,'Pronto; Em obra; Tanto faz'),(14,'Melhor horário de contato?','horario_contato',FALSE,'Manhã; Tarde; Noite; Qualquer'),(15,'Como conheceu a E9?','origem',FALSE,'Instagram; Indicação; Google; Site; Outro');
CREATE OR REPLACE VIEW vw_catalogo_chatbot AS SELECT id,codigo,titulo,tipo,bairro,cidade,condominio,CASE WHEN preco_confirmado THEN preco ELSE NULL END AS preco,area_m2,quartos,suites,vagas,banheiros,valor_condominio,valor_iptu,estagio_obra,status,caracteristicas,aceita_financiamento,aceita_permuta,link_site,link_fotos FROM imoveis WHERE status IN ('disponivel','a_confirmar');
CREATE OR REPLACE VIEW vw_imoveis_disponiveis AS SELECT * FROM vw_catalogo_chatbot WHERE status='disponivel';
CREATE OR REPLACE VIEW vw_encaminhamentos_pendentes AS SELECT e.id,e.motivo,e.resumo,e.criado_em,l.nome,l.telefone,l.temperatura FROM encaminhamentos e JOIN leads l ON l.id=e.lead_id WHERE e.atendido_em IS NULL;
DROP TRIGGER IF EXISTS validar_visita_insert;
DROP TRIGGER IF EXISTS validar_visita_update;
DELIMITER $$
CREATE TRIGGER validar_visita_insert BEFORE INSERT ON visitas FOR EACH ROW BEGIN
 IF NEW.status IN ('pedida','confirmada') AND NEW.data_hora <= NOW() THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='A visita deve ser futura'; END IF;
 IF NEW.status='confirmada' AND NOT EXISTS(SELECT 1 FROM imoveis WHERE id=NEW.imovel_id AND status='disponivel') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Confirme a disponibilidade do imóvel primeiro'; END IF;
 IF NEW.status='pedida' AND NOT EXISTS(SELECT 1 FROM imoveis WHERE id=NEW.imovel_id AND status IN ('disponivel','a_confirmar')) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Imóvel indisponível'; END IF;
END$$
CREATE TRIGGER validar_visita_update BEFORE UPDATE ON visitas FOR EACH ROW BEGIN
 IF NEW.status IN ('pedida','confirmada') AND (NEW.data_hora<>OLD.data_hora OR NEW.status<>OLD.status OR NEW.imovel_id<>OLD.imovel_id) AND NEW.data_hora <= NOW() THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='A visita deve ser futura'; END IF;
 IF NEW.status='confirmada' AND NOT EXISTS(SELECT 1 FROM imoveis WHERE id=NEW.imovel_id AND status='disponivel') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Confirme a disponibilidade do imóvel primeiro'; END IF;
 IF NEW.status='pedida' AND NOT EXISTS(SELECT 1 FROM imoveis WHERE id=NEW.imovel_id AND status IN ('disponivel','a_confirmar')) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Imóvel indisponível'; END IF;
END$$
DELIMITER ;
-- Testes de leitura (sem dados fictícios de clientes)
SHOW FULL TABLES;
SELECT codigo,titulo,preco,area_m2,status FROM vw_catalogo_chatbot;
SELECT COUNT(*) AS total_faq FROM faq;
-- Consultas de exemplo para o backend (usar parâmetros preparados na aplicação):
-- SELECT * FROM vw_catalogo_chatbot WHERE tipo='apartamento' AND preco <= 15000000;
-- SELECT pergunta,resposta FROM faq WHERE ativa=TRUE;
-- SELECT * FROM vw_encaminhamentos_pendentes;
-- Pendências: confirmar disponibilidade, dois preços, quartos, suítes, vagas, taxas,
-- estágio da obra, links, horários, e-mail e políticas comerciais.
-- Integração, envio de WhatsApp, classificação automática e fluxo de consentimento
-- devem ser implementados no backend/chatbot. Não expor o banco diretamente ao navegador.

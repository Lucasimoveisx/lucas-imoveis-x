-- Correções do briefing (31/12/2026) — rodar no SQL Editor do Supabase
-- (projeto lucas-imoveis-x) logado como admin, junto da publicação do site.
-- 1) Botaniq IMV-531: tira terreno/total repetidos (101/101/101), mantém
--    área construída/privativa de 101 m² e grava condoName Botaniq.
-- 2) Guia: apaga comércios fictícios de demonstração da cópia pública e do
--    cadastro interno, se algum resíduo tiver sido publicado.

update public.app_docs
set data = (data - 'lotArea' - 'totalArea') || '{"condoName":"Botaniq"}'::jsonb
where collection = 'properties' and id = 'IMV-531';

update public.public_catalog
set data = (data - 'lotArea' - 'totalArea') || '{"condoName":"Botaniq"}'::jsonb
where collection = 'properties' and id = 'IMV-531';

delete from public.public_catalog
where collection = 'commerces'
  and data->>'name' in (
    'Padaria & Café Aurora', 'Pizzaria Forno da Villa', 'Studio Movimento Vital',
    'Hamburgueria Brasa & Co.', 'Clínica OdontoPrime', 'PetSpa Bichinho Feliz',
    'Mercadinho do Bairro', 'Doceria Doce Encanto', 'LavaRápido Brilho Total',
    'Adega & Vinhos da Serra'
  );

delete from public.app_docs
where collection = 'commerces'
  and data->>'name' in (
    'Padaria & Café Aurora', 'Pizzaria Forno da Villa', 'Studio Movimento Vital',
    'Hamburgueria Brasa & Co.', 'Clínica OdontoPrime', 'PetSpa Bichinho Feliz',
    'Mercadinho do Bairro', 'Doceria Doce Encanto', 'LavaRápido Brilho Total',
    'Adega & Vinhos da Serra'
  );

-- Conferência: imóveis públicos, comércios públicos e Botaniq sem terreno.
select
  (select count(*) from public.public_catalog where collection = 'properties') as imoveis_publicos,
  (select count(*) from public.public_catalog where collection = 'commerces') as comercios_publicos,
  (select data->>'condoName' from public.public_catalog where collection = 'properties' and id = 'IMV-531') as botaniq_condominio,
  (select data->>'lotArea' from public.public_catalog where collection = 'properties' and id = 'IMV-531') as botaniq_terreno;

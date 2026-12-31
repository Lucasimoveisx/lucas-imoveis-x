-- Auditoria completa 36 (31/12/2026) — só correções com fonte local confirmada.
-- Rodar no SQL Editor do Supabase (lucas-imoveis-x) junto da publicação. NÃO aplicado ainda.

-- Títulos caixa alta/CRM -> molde da descrição (469, 582); grafia Villaggio (449, 527)
update public.app_docs set data = jsonb_set(data,'{title}','"Apartamento à venda no Condomínio Yes Ideal Living – Medeiros – Jundiaí/SP – R$ 599.000"') where collection='properties' and id='IMV-469';
update public.public_catalog set data = jsonb_set(data,'{title}','"Apartamento à venda no Condomínio Yes Ideal Living – Medeiros – Jundiaí/SP – R$ 599.000"') where collection='properties' and id='IMV-469';
update public.app_docs set data = jsonb_set(data,'{title}','"Casa à venda no Condomínio Ibi Aram I – Itupeva/SP – R$ 1.499.000"') where collection='properties' and id='IMV-582';
update public.public_catalog set data = jsonb_set(data,'{title}','"Casa à venda no Condomínio Ibi Aram I – Itupeva/SP – R$ 1.499.000"') where collection='properties' and id='IMV-582';
update public.app_docs set data = jsonb_set(data,'{title}', to_jsonb(replace(data->>'title','Villagio','Villaggio'))) where collection='properties' and id in ('IMV-449','IMV-527');
update public.public_catalog set data = jsonb_set(data,'{title}', to_jsonb(replace(data->>'title','Villagio','Villaggio'))) where collection='properties' and id in ('IMV-449','IMV-527');

-- 573: descrição com "Iptu: R$" sem valor -> a confirmar
update public.app_docs set data = jsonb_set(data,'{description}', to_jsonb(replace(data->>'description',' Iptu: R$',' IPTU: a confirmar'))) where collection='properties' and id='IMV-573';
update public.public_catalog set data = jsonb_set(data,'{description}', to_jsonb(replace(data->>'description',' Iptu: R$',' IPTU: a confirmar'))) where collection='properties' and id='IMV-573';

-- 536: terreno 1,78 (parse de 1.780 da descrição) e cidade Itupeva (título/descrição)
update public.app_docs set data = data || '{"lotArea":1780,"city":"Itupeva"}'::jsonb where collection='properties' and id='IMV-536';
update public.public_catalog set data = data || '{"lotArea":1780,"city":"Itupeva"}'::jsonb where collection='properties' and id='IMV-536';

-- 547: resíduo de locação R$ 1.820 em imóvel de venda
update public.app_docs set data = data - 'rent' where collection='properties' and id='IMV-547';
update public.public_catalog set data = data - 'rent' where collection='properties' and id='IMV-547';

-- Apartamentos com terreno = construída (repetido, vaza no feed XML): remover lotArea
update public.app_docs set data = data - 'lotArea' where collection='properties' and id in ('IMV-425','IMV-426','IMV-469','IMV-475','IMV-485','IMV-525','IMV-547','IMV-548');
update public.public_catalog set data = data - 'lotArea' where collection='properties' and id in ('IMV-425','IMV-426','IMV-469','IMV-475','IMV-485','IMV-525','IMV-547','IMV-548');

-- 475: remover 5 fotos duplicadas exatas (18-22; pares MD5 01=20,02=21,03=22,04=19,05=18)
update public.app_docs set data = jsonb_set(data,'{photos}', (select jsonb_agg(x) from jsonb_array_elements(data->'photos') x where x::text !~ '/(18|19|20|21|22)-')) where collection='properties' and id='IMV-475';
update public.public_catalog set data = jsonb_set(data,'{photos}', (select jsonb_agg(x) from jsonb_array_elements(data->'photos') x where x::text !~ '/(18|19|20|21|22)-')) where collection='properties' and id='IMV-475';

select (select count(*) from public.public_catalog where collection='properties') as imoveis_publicos,
       (select count(*) from public.public_catalog where collection='commerces') as comercios_publicos;

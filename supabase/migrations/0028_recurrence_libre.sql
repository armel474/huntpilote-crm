-- 0028 — La récurrence d'un article ne dépend plus de sa sorte.
--
-- La 0012 liait les deux : un produit était forcément ponctuel, un service
-- forcément reconduit. À l'usage la règle est fausse dans les deux sens : un
-- audit ou une refonte est un service vendu une fois, un hébergement ou une
-- licence est un produit qui se reconduit. La sorte dit ce qu'on vend, la
-- récurrence dit à quel rythme on le facture — deux choix distincts.
--
-- Rien d'autre ne s'appuyait sur ce lien : les totaux des offres et des
-- documents se calculent sur `billing`, jamais sur `kind`. Lever la
-- contrainte ne change aucune ligne existante.
alter table public.catalog_item
  drop constraint if exists catalog_item_billing_matches_kind;

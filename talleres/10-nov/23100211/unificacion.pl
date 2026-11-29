% Taller 6 - Unificacion paso a paso
% Valeria Segovia Espinoza - 23100211

% requiere(Tipo, Documento): hechos del dominio
requiere(peligrosa, numero_un).
requiere(sobredimensionada, permiso).

% 1. mismo_puente(+E1, +E2): los dos embarques cruzan por el mismo puente.
%    La variable P aparece dos veces en la cabeza, asi que los dos puentes
%    tienen que unificar con lo mismo. No hace falta cuerpo.
mismo_puente(embarque(_, _, _, P, _), embarque(_, _, _, P, _)).

% 2. falta(+Embarque, -Doc): el embarque requiere el documento Doc y no lo trae.
%    La cabeza toma el tipo y la lista de documentos; requiere/2 dice que
%    documento exige el tipo y \+ member/2 comprueba que no esta en la lista.
falta(embarque(_, _, Tipo, _, Docs), Doc) :-
    requiere(Tipo, Doc),
    \+ member(Doc, Docs).

% 3. aplica_descuento(+PesoKg, +Descuento): una clausula por criterio.
%    El criterio se decide por el atomo que esta en la cabeza.
aplica_descuento(Peso, descuento(Umbral, _, a_partir_de)) :- Peso >= Umbral.
aplica_descuento(Peso, descuento(Umbral, _, mas_de)) :- Peso > Umbral.

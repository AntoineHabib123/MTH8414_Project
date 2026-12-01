include "depot_params.mzn";

% Question 1.7c : plus petite limite du reseau pour laquelle le probleme est realisable.
% Meme modele que Q1.2.mzn, mais la limite du reseau devient une variable L que l'on minimise.
% Le parametre gridLimit du fichier de donnees n'est pas utilise.


% Puissance maximale du chargeur individuel (kW)
float: maxPower = 150.0;


% VARIABLES

% Puissance de recharge du bus b pendant la periode t (kW)
array[BUSES, PERIODS] of var 0.0..maxPower: p;

% Energie dans la batterie du bus b a la fin de la periode t (kWh) ; E[b, 0] = debut de la journee
array[BUSES, 0..nPeriods] of var int2float(reserve)..int2float(capacity): E;

% Limite du reseau (kW) : borne superieure = tous les bus a pleine puissance en meme temps
var 0.0..nBuses * maxPower: L;


% CONTRAINTES (identiques a Q1.2.mzn, sauf la 5 ou gridLimit est remplace par L)

% 1. Batteries pleines au debut de la journee
constraint forall(b in BUSES)(E[b, 0] = capacity);

% 2. Batteries pleines a la fin de la journee
constraint forall(b in BUSES)(E[b, nPeriods] = capacity);

% 3. Recharge interdite lorsque le bus est sur la route
constraint forall(b in BUSES, t in PERIODS)(p[b, t] <= maxPower * (1 - away[b, t]));

% 4. Bilan d'energie de chaque batterie
constraint forall(b in BUSES, t in PERIODS)(E[b, t] = E[b, t - 1] - away[b, t] * cons[b, t] + p[b, t] / periodsPerHour);

% 5. La puissance totale du depot ne depasse jamais L
constraint forall(t in PERIODS)(sum(b in BUSES)(p[b, t]) <= L);


% FONCTION OBJECTIF : la plus petite limite du reseau realisable
solve minimize L;


output
  [ "Limite minimale L (kW) : \(L)\n"
  , "Puissance du depot (kW) : "
  ] ++ [ "\(sum(b in BUSES)(p[b, t])) " | t in PERIODS ] ++ [ "\n" ]
  ++ [ "Bus \(b) p (kW) : " ++ concat([ "\(p[b, t]) " | t in PERIODS ]) ++ "\n" | b in BUSES ];

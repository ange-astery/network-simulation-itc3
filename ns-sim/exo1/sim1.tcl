#Création d'une instance de l'objet simulator
set ns [new Simulator]

#Ouvrir le fichier trace pour nam
set nf [open out.nam w]
$ns namtrace-all $nf

#Définir la procédure de terminaison de la simulation
proc finish {} {
	global ns nf
	$ns flush-trace
	#fermer le fichier trace
	close $nf
	#exécuter le nam avec en entrée le fichier trace
	exec nam out.nam &
	exit 0
}

#Insérer  votre propre code pour la création de la topologie
#et la définition des agents, des évènements...
#création des noeuds
set n0 [$ns node]
set n1 [$ns node]

#connecter les noeuds
$ns duplex-link $n0 $n1 1Mb 10ms DropTail

#créer un agent UDP et l'attacher à n0
set udp_agent [new Agent/UDP]
$ns attach-agent $n0 $udp_agent

#créer la source de trafic
set cbr [new Application/Traffic/CBR]
$cbr set packetSize_ 500 
$cbr set interval_ 5ms

#connecter la source à l'agent udp
$cbr attach-agent $udp_agent

#création de l'agent null
set null_agent [new Agent/Null]

#connection de l'agent null au noeud 1
$ns attach-agent $n1 $null_agent

#connecter les deux agent null et udp
$ns connect $udp_agent $null_agent

#déclancheons le trafic à t=1s et arrêter à t=4.5
$ns at 1.0 "$cbr start"
$ns at 4.5 "$cbr stop"

#arrêter à 5secondes
$ns at 5 "finish"






#Appeler la procédure de terminaison après un temps t (ex t=5s)
$ns at 5.0 "finish" 

#Exécuter la simulation
$ns run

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

#create nodes
set n0 [$ns node]
set n1 [$ns node]

#create link
$ns duplex-link $n0 $n1 1Mb 10ms DropTail

#create udp agent and attach
set udp [new Agent/UDP]
$ns attach-agent $n0 $udp

set cbr [new Application/Traffic/CBR]
$cbr set packetSize_ 500
$cbr set interval_ 0.005

$cbr attach-agent $udp

#create null agent
set null [new Agent/Null]
$ns attach-agent $n1 $null

#connect the agents
$ns connect $udp $null

$ns at 1.0 "$cbr start"
$ns at 4.5 "$cbr stop"

#arrêter à 5secondes
$ns at 5 "finish"






#Appeler la procédure de terminaison après un temps t (ex t=5s)
$ns at 5.0 "finish" 

#Exécuter la simulation
$ns run
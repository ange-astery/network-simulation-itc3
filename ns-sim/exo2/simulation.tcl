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
set n2 [$ns node]
set n3 [$ns node]

#definition des couleurs
$ns color 1 Blue
$ns color 2 Orange

#connecter les noeuds
$ns duplex-link $n0 $n2 2Mb 10ms DropTail
$ns duplex-link-op  $n0 $n2 orient right-down
$ns duplex-link $n1 $n2 2Mb 10ms DropTail
$ns duplex-link-op  $n1 $n2 orient right-up
$ns duplex-link $n2 $n3 1.7Mb 20ms DropTail
$ns duplex-link-op  $n2 $n3 orient right

#32les agents de chaque noeud
#noeud 0
set tcp_agent [new Agent/TCP]
$tcp_agent set class_ 1
set ftp_traffic [new Application/FTP]
$ns attach-agent $n0 $tcp_agent
$ftp_traffic attach-agent $tcp_agent

#noeud 1
set udp_agent [new Agent/UDP]
$udp_agent set class_ 2
set cbr_traffic [new Application/Traffic/CBR]
$cbr_traffic set packetSize_ 1000
$cbr_traffic set rate_ 1Mb
$ns attach-agent $n1 $udp_agent
$cbr_traffic attach-agent $udp_agent

#noeud 3
set tcp_agent_sink [new Agent/TCPSink]
set null_agent [new Agent/Null]
$ns attach-agent $n3 $tcp_agent_sink
$ns attach-agent $n3 $null_agent

$ns queue-limit $n2 $n3 10

#connecter les agents
$ns connect $udp_agent $null_agent
$ns connect $tcp_agent $tcp_agent_sink



#déclancheons le trafic à t=1s et arrêter à t=4.5
$ns at 0.1 "$cbr_traffic start"
$ns at 1.0 "$ftp_traffic start"

$ns at 4.0 "$ftp_traffic stop"
$ns at 4.5 "$cbr_traffic stop"


#arrêter à 5secondes
$ns at 5 "finish"






#Appeler la procédure de terminaison après un temps t (ex t=5s)
$ns at 5.0 "finish" 

#Exécuter la simulation
$ns run

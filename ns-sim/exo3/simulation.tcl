#Création d'une instance de l'objet simulator
set ns [new Simulator]

$ns rtproto LS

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


#couleurs
$ns color 1 Blue
$ns color 2 Orange

#creation du noeud
for {set i 1} {$i <= 8} {set i [expr $i+1]} {
	set n$i [$ns node]
}

$ns duplex-link $n1 $n3 10Mb 10ms DropTail
$ns duplex-link $n3 $n2 10Mb 10ms DropTail
$ns duplex-link $n3 $n4 10Mb 10ms DropTail
$ns duplex-link $n3 $n5 10Mb 10ms DropTail
$ns duplex-link $n4 $n6 10Mb 10ms DropTail
$ns duplex-link $n5 $n8 10Mb 10ms DropTail
$ns duplex-link $n6 $n7 10Mb 10ms DropTail
$ns duplex-link $n8 $n7 10Mb 10ms DropTail


$ns duplex-link-op $n1 $n3 orient right
$ns duplex-link-op $n2 $n3 orient left
$ns duplex-link-op $n3 $n4 orient right-down
$ns duplex-link-op $n3 $n5 orient left
$ns duplex-link-op $n4 $n6 orient right-down
$ns duplex-link-op $n5 $n8 orient right-down
$ns duplex-link-op $n6 $n7 orient left-down
$ns duplex-link-op $n8 $n7 orient right

set udp1 [new Agent/UDP]
$udp1 set packetSize_ 500
$udp1 set interval_ 0.005
$ns attach-agent $n1 $udp1
$udp1 set class_ 1

set udp2 [new Agent/UDP]
$udp2 set packetSize_ 500
$udp2 set interval_ 0.005
$ns attach-agent $n2 $udp2
$udp2 set class_ 2

set null [new Agent/Null]
$ns attach-agent $n8 $null

$ns connect $udp1 $null
$ns connect $udp2 $null

set cbr1 [new Application/Traffic/CBR]
$cbr1 attach-agent $udp1

set cbr2 [new Application/Traffic/CBR]
$cbr2 attach-agent $udp2

$ns at 1.0 "$cbr1 start"
$ns at 2.0 "$cbr2 start"
$ns rtmodel-at 4.0 down $n5 $n8
$ns rtmodel-at 5.0 up $n5 $n8


#Appeler la procédure de terminaison après un temps t (ex t=5s)
$ns at 8.0 "finish" 

#Exécuter la simulation
$ns run

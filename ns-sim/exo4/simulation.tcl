#Création d'une instance de l'objet simulator
set ns [new Simulator]

$ns rtproto DV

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

set A [$ns node]
$A label "A"
set B [$ns node]
set C [$ns node]
set D [$ns node]
$A shape "hexagon"
$D shape "hexagon"



#creation du noeud
for {set i 1} {$i <= 3} {set i [expr $i+1]} {
	set CD$i [$ns node]
}

$ns duplex-link $A $C 10Mb 10ms DropTail
$ns duplex-link $A $B 10Mb 10ms DropTail
$ns duplex-link $B $C 10Mb 10ms DropTail
$ns duplex-link $B $D 10Mb 10ms DropTail

$ns duplex-link $C $CD1 10Mb 10ms DropTail
$ns duplex-link $CD1 $CD2 10Mb 10ms DropTail
$ns duplex-link $CD2 $CD3 10Mb 10ms DropTail
$ns duplex-link $CD3 $D 10Mb 10ms DropTail

$ns duplex-link-op $A $C orient right-down
$ns duplex-link-op $A $B orient left-down
$ns duplex-link-op $B $C orient right
$ns duplex-link-op $B $D orient right-down

$ns duplex-link-op $C $CD1 orient left-down
$ns duplex-link-op $CD1 $CD2 orient left-down
$ns duplex-link-op $CD2 $CD3 orient left-down
$ns duplex-link-op $CD3 $D orient left-down



set tcp [new Agent/TCP]
$ns attach-agent $A $tcp
$tcp set class_ 1

set sink [new Agent/TCPSink]
$ns attach-agent $D $sink

$ns connect $tcp $sink

set ftp [new Application/FTP]
$ftp attach-agent $tcp


$ns at 1.0 "$ftp start"
$ns at 7.0 "$ftp stop"

$ns rtmodel-at 3.48 down $B $D
$ns rtmodel-at 4.95 up $B $D



#Appeler la procédure de terminaison après un temps t (ex t=5s)
$ns at 8.0 "finish" 

#Exécuter la simulation
$ns run

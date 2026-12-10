set ns [new Simulator]

# Choix du protocole de routage dynamique :

# $ns rtproto LS

$ns color 1 Blue
$ns color 2 Red

set nf [open out_tp2_ex1.nam w]
$ns namtrace-all $nf
set tf [open out_tp2_ex1.tr w]
$ns trace-all $tf

proc finish {} {
    global ns nf tf
    $ns flush-trace
    close $nf
    close $tf
    exec nam out_tp2_ex1.nam &
    exit 0
}

# Création des 8 nœuds (n1 à n8)
for {set i 1} {$i <= 8} {incr i} {
    set n($i) [$ns node]
}

# Création des liens duplex (10Mb, 10ms, DropTail) selon la Figure 1
$ns duplex-link $n(1) $n(3) 10Mb 10ms DropTail
$ns duplex-link $n(2) $n(3) 10Mb 10ms DropTail
$ns duplex-link $n(3) $n(4) 10Mb 10ms DropTail
$ns duplex-link $n(3) $n(5) 10Mb 10ms DropTail
$ns duplex-link $n(4) $n(6) 10Mb 10ms DropTail
$ns duplex-link $n(5) $n(8) 10Mb 10ms DropTail
$ns duplex-link $n(6) $n(7) 10Mb 10ms DropTail
$ns duplex-link $n(7) $n(8) 10Mb 10ms DropTail

# Orientation visuelle pour correspondre à la Figure 1
$ns duplex-link-op $n(1) $n(3) orient right-down
$ns duplex-link-op $n(2) $n(3) orient left-down
$ns duplex-link-op $n(3) $n(4) orient right-down
$ns duplex-link-op $n(3) $n(5) orient left-down
$ns duplex-link-op $n(4) $n(6) orient right-down
$ns duplex-link-op $n(5) $n(8) orient right-down
$ns duplex-link-op $n(6) $n(7) orient left-down
$ns duplex-link-op $n(7) $n(8) orient left

# Agents de transport et sources CBR
# Flux 1 : N1 -> N8
set udp1 [new Agent/UDP]
$udp1 set class_ 1
$ns attach-agent $n(1) $udp1
set cbr1 [new Application/Traffic/CBR]
$cbr1 set packetSize_ 500
$cbr1 set interval_ 0.005
$cbr1 attach-agent $udp1

# Flux 2 : N2 -> N8
set udp2 [new Agent/UDP]
$udp2 set class_ 2
$ns attach-agent $n(2) $udp2
set cbr2 [new Application/Traffic/CBR]
$cbr2 set packetSize_ 500
$cbr2 set interval_ 0.005
$cbr2 attach-agent $udp2

# Récepteurs Null sur N8
set null1 [new Agent/Null]
$ns attach-agent $n(8) $null1
set null2 [new Agent/Null]
$ns attach-agent $n(8) $null2

$ns connect $udp1 $null1
$ns connect $udp2 $null2

# Cinématique du trafic
$ns at 1.0 "$cbr1 start"
$ns at 2.0 "$cbr2 start"
$ns at 6.0 "$cbr2 stop"
$ns at 7.0 "$cbr1 stop"

# Rupture et rétablissement du lien entre N5 et N8
$ns rtmodel-at 4.0 down $n(5) $n(8)
$ns rtmodel-at 5.0 up $n(5) $n(8)

$ns at 8.0 "finish"
$ns run
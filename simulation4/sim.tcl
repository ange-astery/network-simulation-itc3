set ns [new Simulator]
$ns rtproto DV

set nf [open out_tp2_ex2.nam w]
$ns namtrace-all $nf

# Fichier pour tracer la fenêtre cwnd dans Xgraph
set winfile [open cwnd_tcp.tr w]

proc finish {} {
    global ns nf winfile
    $ns flush-trace
    close $nf
    close $winfile
    exec nam out_tp2_ex2.nam &
    exec xgraph cwnd_tcp.tr -geometry 800x400 &
    exit 0
}

# Création des nœuds principaux A, B, C, D
set A [$ns node]
set B [$ns node]
set C [$ns node]
set D [$ns node]

# Création des 3 nœuds intermédiaires pour émuler le coût 4 entre C et D
set R1 [$ns node]
set R2 [$ns node]
set R3 [$ns node]

# Labels et formes demandés dans l'énoncé
$A label "A"
$B label "B"
$C label "C"
$D label "D"
$A shape hexagon
$D shape hexagon

# Création des liens duplex (10Mb, 10ms, DropTail)
$ns duplex-link $A $B 10Mb 10ms DropTail
$ns duplex-link $A $C 10Mb 10ms DropTail
$ns duplex-link $B $C 10Mb 10ms DropTail
$ns duplex-link $B $D 10Mb 10ms DropTail

# Chaîne C - R1 - R2 - R3 - D (coût total = 4 sauts)
$ns duplex-link $C $R1 10Mb 10ms DropTail
$ns duplex-link $R1 $R2 10Mb 10ms DropTail
$ns duplex-link $R2 $R3 10Mb 10ms DropTail
$ns duplex-link $R3 $D 10Mb 10ms DropTail

# Orientation visuelle (losange Figure 2)
$ns duplex-link-op $A $B orient left-down
$ns duplex-link-op $A $C orient right-down
$ns duplex-link-op $B $C orient right
$ns duplex-link-op $B $D orient right-down
$ns duplex-link-op $C $D orient left-down

# Configuration TCP (A -> D)
set tcp [new Agent/TCP]
$ns attach-agent $A $tcp
set sink [new Agent/TCPSink]
$ns attach-agent $D $sink
$ns connect $tcp $sink

set ftp [new Application/FTP]
$ftp attach-agent $tcp

# Procédure pour relever cwnd_ toutes les 0.05s
proc plotWindow {tcpSource file} {
    global ns
    set time 0.05
    set now [$ns now]
    set cwnd [$tcpSource set cwnd_]
    puts $file "$now $cwnd"
    $ns at [expr $now+$time] "plotWindow $tcpSource $file"
}

# Planification des événements
$ns at 0.1 "plotWindow $tcp $winfile"
$ns at 1.0 "$ftp start"
$ns at 3.48 "$ns rtmodel-at 3.48 down $B $D"
$ns at 4.95 "$ns rtmodel-at 4.95 up $B $D"
$ns at 7.0 "$ftp stop"
$ns at 8.0 "finish"

$ns run
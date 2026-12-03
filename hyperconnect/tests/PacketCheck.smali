.class public Llocal/interconnect/cellular/Check;
.super Ljava/lang/Object;
.method public static main([Ljava/lang/String;)V
.locals 4
const/16 v0, 11
new-array v0, v0, [B
fill-array-data v0, :input0
const/4 v1, 1
invoke-static {v0,v1}, Llocal/interconnect/cellular/Packets;->service([BB)[B
move-result-object v0
const/16 v1, 12
new-array v1, v1, [B
fill-array-data v1, :output0
invoke-static {v0,v1}, Ljava/util/Arrays;->equals([B[B)Z
move-result v2
if-eqz v2, :failed
const/16 v0, 9
new-array v0, v0, [B
fill-array-data v0, :input1
const/4 v1, 0
invoke-static {v0,v1}, Llocal/interconnect/cellular/Packets;->service([BB)[B
move-result-object v0
const/16 v1, 12
new-array v1, v1, [B
fill-array-data v1, :output1
invoke-static {v0,v1}, Ljava/util/Arrays;->equals([B[B)Z
move-result v2
if-eqz v2, :failed
const/16 v0, 12
new-array v0, v0, [B
fill-array-data v0, :input2
const/4 v1, 0
invoke-static {v0,v1}, Llocal/interconnect/cellular/Packets;->service([BB)[B
move-result-object v0
const/16 v1, 12
new-array v1, v1, [B
fill-array-data v1, :output2
invoke-static {v0,v1}, Ljava/util/Arrays;->equals([B[B)Z
move-result v2
if-eqz v2, :failed
const/16 v0, 7
new-array v0, v0, [B
fill-array-data v0, :input3
const/4 v1, 1
invoke-static {v0,v1}, Llocal/interconnect/cellular/Packets;->network([BI)[B
move-result-object v0
const/16 v1, 7
new-array v1, v1, [B
fill-array-data v1, :output3
invoke-static {v0,v1}, Ljava/util/Arrays;->equals([B[B)Z
move-result v2
if-eqz v2, :failed
const/16 v0, 5
new-array v0, v0, [B
fill-array-data v0, :input4
const/4 v1, 0
invoke-static {v0,v1}, Llocal/interconnect/cellular/Packets;->network([BI)[B
move-result-object v0
const/16 v1, 6
new-array v1, v1, [B
fill-array-data v1, :output4
invoke-static {v0,v1}, Ljava/util/Arrays;->equals([B[B)Z
move-result v2
if-eqz v2, :failed
const/16 v0, 5
new-array v0, v0, [B
fill-array-data v0, :input5
const/4 v1, 1
invoke-static {v0,v1}, Llocal/interconnect/cellular/Packets;->network([BI)[B
move-result-object v0
const/16 v1, 5
new-array v1, v1, [B
fill-array-data v1, :output5
invoke-static {v0,v1}, Ljava/util/Arrays;->equals([B[B)Z
move-result v2
if-eqz v2, :failed
sget-object v0, Ljava/lang/System;->out:Ljava/io/PrintStream;
const-string v1, "Six stock protocol packet cases passed"
invoke-virtual {v0,v1}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V
return-void
:failed
new-instance v0, Ljava/lang/AssertionError;
invoke-direct {v0}, Ljava/lang/AssertionError;-><init>()V
throw v0
:input0
.array-data 1
0x1t 0x5t 0x0t 0x7t 0x2t 0x0t 0x2t 0x0t 0x1t 0x0t 0x1t
.end array-data
:output0
.array-data 1
0x2t 0x5t 0x0t 0x6t 0x2t 0x0t 0x2t 0x0t 0x1t 0x1t 0x0t 0x1t
.end array-data
:input1
.array-data 1
0x1t 0x5t 0x0t 0x5t 0x1t 0x1t 0x0t 0x0t 0x2t
.end array-data
:output1
.array-data 1
0x2t 0x5t 0x0t 0x6t 0x1t 0x1t 0x0t 0x0t 0x2t 0x0t 0x0t 0x1t
.end array-data
:input2
.array-data 1
0x2t 0x5t 0x0t 0x6t 0x1t 0x1t 0x0t 0x0t 0x2t 0x1t 0x0t 0x1t
.end array-data
:output2
.array-data 1
0x2t 0x5t 0x0t 0x6t 0x1t 0x1t 0x0t 0x0t 0x2t 0x1t 0x0t 0x1t
.end array-data
:input3
.array-data 1
0x1t 0x7t 0x0t 0x3t 0x2t 0x0t 0x1t
.end array-data
:output3
.array-data 1
0x2t 0x7t 0x0t 0x3t 0x2t 0x1t 0x1t
.end array-data
:input4
.array-data 1
0x1t 0x7t 0x0t 0x1t 0x1t
.end array-data
:output4
.array-data 1
0x2t 0x7t 0x0t 0x2t 0x1t 0x0t
.end array-data
:input5
.array-data 1
0x1t 0x9t 0x0t 0x1t 0x1t
.end array-data
:output5
.array-data 1
0x1t 0x9t 0x0t 0x1t 0x1t
.end array-data
.end method

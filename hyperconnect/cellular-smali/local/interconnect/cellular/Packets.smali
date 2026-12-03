.class public final Llocal/interconnect/cellular/Packets;
.super Ljava/lang/Object;

# Preserve the vendor-computed status and enable flag. Use the stock v2 layout.
.method public static service([BB)[B
    .locals 5
    array-length v0, p0
    const/16 v1, 0x9
    if-eq v0, v1, :check
    const/16 v2, 0xb
    if-ne v0, v2, :unchanged
    :check
    const/4 v2, 0x0
    const/4 v3, 0x1
    aget-byte v4, p0, v2
    if-ne v4, v3, :unchanged
    aget-byte v4, p0, v3
    const/4 v0, 0x5
    if-ne v4, v0, :unchanged
    const/16 v4, 0xc
    new-array v4, v4, [B
    invoke-static {p0,v2,v4,v2,v1}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V
    const/4 v0, 0x2
    aput-byte v0, v4, v2
    const/4 v0, 0x3
    const/4 v2, 0x6
    aput-byte v2, v4, v0
    aput-byte p1, v4, v1
    const/16 v0, 0xb
    aput-byte v3, v4, v0
    return-object v4
    :unchanged
    return-object p0
.end method

# The peer also checks the version in the network capability response.
.method public static network([BI)[B
    .locals 5
    array-length v0, p0
    const/4 v1, 0x5
    if-eq v0, v1, :check
    const/4 v2, 0x7
    if-ne v0, v2, :unchanged
    :check
    const/4 v2, 0x0
    const/4 v3, 0x1
    aget-byte v4, p0, v2
    if-ne v4, v3, :unchanged
    aget-byte v4, p0, v3
    const/4 v3, 0x7
    if-ne v4, v3, :unchanged
    if-ne v0, v1, :copy
    const/4 v0, 0x6
    :copy
    invoke-static {p0,v0}, Ljava/util/Arrays;->copyOf([BI)[B
    move-result-object v4
    const/4 v3, 0x2
    aput-byte v3, v4, v2
    add-int/lit8 v0, v0, -0x4
    const/4 v2, 0x3
    aput-byte v0, v4, v2
    int-to-byte p1, p1
    aput-byte p1, v4, v1
    return-object v4
    :unchanged
    return-object p0
.end method

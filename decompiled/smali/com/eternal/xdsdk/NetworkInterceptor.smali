.class public Lcom/eternal/xdsdk/NetworkInterceptor;
.super Ljava/lang/Object;

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public static shouldBlockKeyValidation()Z
    .locals 1
    const/4 v0, 0x1
    return v0
.end method

.method public static getValidKey()Ljava/lang/String;
    .locals 1
    const-string v0, "LLM"
    return-object v0
.end method

.method public static isKeyValid(Ljava/lang/String;)Z
    .locals 2
    invoke-static {}, Lcom/eternal/xdsdk/NetworkInterceptor;->getValidKey()Ljava/lang/String;
    move-result-object v0
    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    return v1
.end method

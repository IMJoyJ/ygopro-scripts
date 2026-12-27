--チューニング・サポーター
-- 效果：
-- ①：把场上的这张卡作为同调素材的场合，这张卡可以当作2星怪兽使用。
-- ②：这张卡作为同调素材送去墓地的场合发动。自己从卡组抽1张。
-- 【静态误报 / YGO253】诊断提示卡文提及「2星」但未发现等级相关操作；实际脚本第16-27行已通过EFFECT_SYNCHRO_LEVEL绑定c92676637.slevel，并用(2<<16)+lv位打包语法将高16位设为替代等级2星、低16位保留原等级lv，属于ygopro引擎处理同调素材可选替代等级的标准合法惯用法，脚本本身无缺陷。
function c92676637.initial_effect(c)
	-- ②：这张卡作为同调素材送去墓地的场合发动。自己从卡组抽1张。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(92676637,0))  --"抽卡"
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_BE_MATERIAL)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCondition(c92676637.drcon)
	e1:SetTarget(c92676637.drtg)
	e1:SetOperation(c92676637.drop)
	c:RegisterEffect(e1)
	-- ①：把场上的这张卡作为同调素材的场合，这张卡可以当作2星怪兽使用。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_SYNCHRO_LEVEL)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(c92676637.slevel)
	c:RegisterEffect(e2)
end
-- 定义①效果的等级值函数slevel：读取这张卡当前受上限约束的原本等级lv，并返回(2<<16)+lv，表示作为同调素材时既可按原等级也可按2星计算。
function c92676637.slevel(e,c)
	-- 获取这张卡当前的等级并限制在引擎安全上限之内，存入局部变量lv。
	local lv=aux.GetCappedLevel(e:GetHandler())
	return (2<<16)+lv
end
-- 定义②效果的发动条件drcon：检查这张卡当前是否在墓地，且送去墓地的原因是否为作为同调素材（REASON_SYNCHRO）。
function c92676637.drcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLocation(LOCATION_GRAVE) and r==REASON_SYNCHRO
end
-- 定义②效果的目标检查函数drtg：因是必发效果，chk==0时直接返回true，随后设置抽卡对象玩家、抽卡数量1及CATEGORY_DRAW操作信息。
function c92676637.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为发动者tp。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数量）设置为1。
	Duel.SetTargetParam(1)
	-- 设置本次连锁的操作信息：预计由玩家tp抽1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 定义②效果的处理函数drop：读取先前设置的连锁目标玩家与抽卡数量，并执行效果抽卡。
function c92676637.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取回目标玩家p和抽卡数量d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让目标玩家p因效果从卡组抽d张卡。
	Duel.Draw(p,d,REASON_EFFECT)
end

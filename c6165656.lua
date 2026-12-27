--CNo.88 ギミック・パペット－ディザスター・レオ
-- 效果：
-- 9星怪兽×4
-- 这张卡用以「No.88 机关傀儡-命运狮子」为对象的「升阶魔法」魔法卡的效果才能特殊召唤。自己结束阶段，对方基本分是2000以下而这张卡没有超量素材的场合，自己决斗胜利。
-- ①：场上的这张卡不会成为效果的对象。
-- ②：1回合1次，把这张卡1个超量素材取除才能发动。给与对方1000伤害。
-- 【静态分析核查：误报/引擎合法惯用法】YGO253 提示未发现「9星」等级相关判定，但「9星怪兽×4」属于卡面超量召唤素材栏文本；本卡实际上不能通常超量召唤，而是通过 e1（EFFECT_SPSUMMON_CONDITION）限定只能用「升阶魔法」魔法卡的效果特殊召唤，因此脚本无需出现等级 9 的判定代码。
function c6165656.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡用以「No.88 机关傀儡-命运狮子」为对象的「升阶魔法」魔法卡的效果才能特殊召唤。（注：splimit 仅校验来源为取对象的「升阶魔法」魔法卡，未额外校验其对象是否为「No.88 机关傀儡-命运狮子」，严格来说依赖各升阶魔法自身效果配合）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(c6165656.splimit)
	c:RegisterEffect(e1)
	-- ①：场上的这张卡不会成为效果的对象。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ②：1回合1次，把这张卡1个超量素材取除才能发动。给与对方1000伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(6165656,0))  --"伤害"
	e3:SetCategory(CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCost(c6165656.cost)
	e3:SetTarget(c6165656.target)
	e3:SetOperation(c6165656.operation)
	c:RegisterEffect(e3)
	-- 自己结束阶段，对方基本分是2000以下而这张卡没有超量素材的场合，自己决斗胜利。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCode(EVENT_ADJUST)
	e4:SetOperation(c6165656.winop)
	c:RegisterEffect(e4)
end
-- 登记本卡的「No.」编号为 88，供 aux.GetXyzNumber 等函数识别。
aux.xyz_number[6165656]=88
-- 定义特殊召唤限制函数：仅允许来源效果的卡片属于「升阶魔法」字段（0x95）、类型为魔法卡且为取对象效果（EFFECT_FLAG_CARD_TARGET）时特殊召唤。注：未直接校验取对象目标是否为「No.88 机关傀儡-命运狮子」。
function c6165656.splimit(e,se,sp,st)
	return se:GetHandler():IsSetCard(0x95) and se:GetHandler():IsType(TYPE_SPELL)
		and se:IsHasProperty(EFFECT_FLAG_CARD_TARGET)
end
-- 定义②效果的 cost 函数：检查并作为代价取除这张卡的1个超量素材。
function c6165656.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 定义②效果的 target 函数：将对方设为对象玩家、伤害数值设为 1000，并登记伤害操作信息。
function c6165656.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为对方（1-tp）。
	Duel.SetTargetPlayer(1-tp)
	-- 将当前连锁的对象参数设置为伤害值 1000。
	Duel.SetTargetParam(1000)
	-- 设置当前连锁的操作信息：声明将对对方玩家造成 1000 点伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,1000)
end
-- 定义②效果的 operation 函数：读取对象玩家与伤害参数，给与对方 1000 点效果伤害。
function c6165656.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出对象玩家 p 与对象参数（伤害值）d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果伤害的方式对玩家 p 造成 d 点伤害。
	Duel.Damage(p,d,REASON_EFFECT)
end
-- 定义特殊胜利检查函数：在每次状态调整（EVENT_ADJUST）时检测若为自己回合的结束阶段、对方基本分在 2000 以下且这张卡没有超量素材，则判定自己以专属胜利原因（0x18）决斗胜利。
function c6165656.winop(e,tp,eg,ep,ev,re,r,rp)
	local WIN_REASON_DISASTER_LEO=0x18
	-- 检查当前是否为自己回合（TurnPlayer == tp）且处于结束阶段（PHASE_END）。
	if Duel.GetTurnPlayer()==tp and Duel.GetCurrentPhase()==PHASE_END
		-- 检查对方基本分是否小于等于 2000，且这张卡的超量素材数量是否为 0。
		and Duel.GetLP(1-tp)<=2000 and e:GetHandler():GetOverlayCount()==0 then
		-- 满足特殊胜利条件时，令自己玩家以 WIN_REASON_DISASTER_LEO（0x18）赢得决斗。
		Duel.Win(tp,WIN_REASON_DISASTER_LEO)
	end
end

--シノビネクロ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡已在怪兽区域存在的状态，从自己墓地有这张卡以外的不死族怪兽特殊召唤的场合才能发动。自己从卡组抽1张。那之后，选1张手卡丢弃。
-- ②：墓地的这张卡为让效果发动而被除外的场合或者被效果除外的场合才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
function c90020780.initial_effect(c)
	-- 对应效果原文：这个卡名的①②的效果1回合各能使用1次。①：这张卡已在怪兽区域存在的状态，从自己墓地有这张卡以外的不死族怪兽特殊召唤的场合才能发动。自己从卡组抽1张。那之后，选1张手卡丢弃。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW+CATEGORY_HANDES_SELF)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,90020780)
	e1:SetCondition(c90020780.drcon)
	e1:SetTarget(c90020780.drtg)
	e1:SetOperation(c90020780.drop)
	c:RegisterEffect(e1)
	-- 对应效果原文：②：墓地的这张卡为让效果发动而被除外的场合或者被效果除外的场合才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。（以及②的1回合1次限制）
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_REMOVE)
	e2:SetCountLimit(1,90020781)
	e2:SetCondition(c90020780.spcon)
	e2:SetTarget(c90020780.sptg)
	e2:SetOperation(c90020780.spop)
	c:RegisterEffect(e2)
end
-- ①的事件过滤函数：判定怪兽在墓地时控制者为己方且为不死族怪兽
function c90020780.cfilter(c,tp)
	return c:IsPreviousLocation(LOCATION_GRAVE) and c:IsPreviousControler(tp) and c:IsRace(RACE_ZOMBIE)
end
-- ①的发动条件：排除自身包含在同一批特殊召唤中的情况，并确认其余被特召怪兽中存在从己方墓地登场的己方不死族怪兽
function c90020780.drcon(e,tp,eg,ep,ev,re,r,rp)
	if eg:IsContains(e:GetHandler()) then return false end
	return eg:IsExists(c90020780.cfilter,1,e:GetHandler(),tp)
end
-- ①的目标函数：检查己方能否抽1张卡，设置对象玩家与抽卡数量，并登记抽卡与丢弃手卡的操作信息
function c90020780.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方是否能够通过效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为己方 tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为 1（预计抽卡数）
	Duel.SetTargetParam(1)
	-- 登记预计己方抽1张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
	-- 登记预计己方丢弃1张手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,1)
end
-- ①的效果处理：按连锁对象信息抽1张卡，成功后洗切手卡并中断效果再让己方选1张手卡丢弃
function c90020780.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 读取当前连锁设定的对象玩家 p 与抽卡数 d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果原因让玩家 p 抽 d 张卡，并在成功抽到卡时继续后续处理
	if Duel.Draw(p,d,REASON_EFFECT)~=0 then
		-- 洗切己方手卡以重置抽卡与既有手卡的可区分状态
		Duel.ShuffleHand(tp)
		-- 调用 BreakEffect 使“抽卡”与“那之后丢弃手卡”视为不同时处理
		Duel.BreakEffect()
		-- 让己方选择1张手卡以效果丢弃原因送去墓地
		Duel.DiscardHand(tp,nil,1,1,REASON_EFFECT+REASON_DISCARD)
	end
end
-- ②的发动条件：判定自身原本位于墓地，且因效果除外或为发动入连锁效果作为代价除外
function c90020780.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_GRAVE) and (c:IsReason(REASON_EFFECT)
		-- 【非缺陷 / Info 风格建议】YGO109：在 ocgcore/effect.h 中 EFFECT_TYPES_CHAIN_LINK = 0x7f0，因此 re:IsHasType(0x7f0) 与标准接口 re:IsActivated() 完全等价，无功能缺陷；改用 re:IsActivated() 可读性更好（注：顺带未对 re 判空，但 REASON_COST 触发通常伴随有效 re）
		or c:IsReason(REASON_COST) and re:IsHasType(0x7f0))
end
-- ②的目标函数：检查己方主要怪兽区有空位且墓地/除外区中的这张卡可被特殊召唤
function c90020780.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方主要怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记预计特殊召唤这张卡自身的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ②的效果处理：若这张卡仍与效果关联则特殊召唤到己方场上，并给其附加不会因无效而消失的“从场上离开的场合除外”重定向效果
function c90020780.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认这张卡仍与当前连锁关联并将其表侧特殊召唤到己方场上
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 对应效果原文：这个效果特殊召唤的这张卡从场上离开的场合除外。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1)
	end
end

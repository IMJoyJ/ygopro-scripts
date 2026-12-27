--白闘気双頭神龍
-- 效果：
-- 同调怪兽调整＋调整以外的怪兽1只以上
-- ①：自己回合这张卡同调召唤成功时才能发动。在自己场上把1只「神龙衍生物」（鱼族·水·10星·攻3300/守3000）守备表示特殊召唤。
-- ②：对方回合1次，自己场上没有衍生物的场合才能发动。在自己场上把1只「神龙衍生物」特殊召唤。
-- ③：这张卡被对方的效果破坏送去墓地的场合，若自己场上有「神龙衍生物」存在则能发动。这张卡守备表示特殊召唤。
function c89907227.initial_effect(c)
	-- 【脚本缺陷/YGO318】同调怪兽调整＋调整以外的怪兽1只以上。注册同调召唤手续时使用了Card.IsType而非素材专用接口Card.IsSynchroType。影响：若处于魔法与陷阱区等位置的怪兽卡具备同调素材资格，Card.IsType无法正确匹配TYPE_SYNCHRO导致漏检合法素材。正确写法：aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsSynchroType,TYPE_SYNCHRO),aux.NonTuner(nil),1)。
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsType,TYPE_SYNCHRO),aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：自己回合这张卡同调召唤成功时才能发动。在自己场上把1只「神龙衍生物」（鱼族·水·10星·攻3300/守3000）守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(89907227,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c89907227.tkcon)
	e1:SetTarget(c89907227.tktg)
	e1:SetOperation(c89907227.tkop)
	c:RegisterEffect(e1)
	-- ②：对方回合1次，自己场上没有衍生物的场合才能发动。在自己场上把1只「神龙衍生物」特殊召唤。（注意：e2复用了①的tktg，该target检查POS_FACEUP_DEFENSE，但tkop2以POS_FACEUP特殊召唤，表示形式封锁下可能存在检查与实际处理口径不一致）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(89907227,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCountLimit(1)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMING_BATTLE_START+TIMING_END_PHASE)
	e2:SetCondition(c89907227.tkcon2)
	e2:SetTarget(c89907227.tktg)
	e2:SetOperation(c89907227.tkop2)
	c:RegisterEffect(e2)
	-- ③：这张卡被对方的效果破坏送去墓地的场合，若自己场上有「神龙衍生物」存在则能发动。这张卡守备表示特殊召唤。（注意：sptg第77行存在YGO311缺陷，详见第28条注释）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(89907227,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_ACTIVATE_CONDITION)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCondition(c89907227.spcon)
	e3:SetTarget(c89907227.sptg)
	e3:SetOperation(c89907227.spop)
	c:RegisterEffect(e3)
end
c89907227.material_type=TYPE_SYNCHRO
-- ①效果的发动条件函数：检查当前是否为自己回合且这张卡是通过同调召唤出场的。
function c89907227.tkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家为己方（tp）且自身召唤方式为同调召唤（SUMMON_TYPE_SYNCHRO）。
	return Duel.GetTurnPlayer()==tp and e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- ①与②效果共用的目标函数：检查己方怪兽区是否有空位且能守备表示特殊召唤「神龙衍生物」，并声明衍生物与特殊召唤操作信息。
function c89907227.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
	-- 检查己方玩家是否能以表侧守备表示特殊召唤1只「神龙衍生物」（鱼族·水·10星·攻3300/守3000）。
	and Duel.IsPlayerCanSpecialSummonMonster(tp,89907228,0,TYPES_TOKEN_MONSTER,3300,3000,10,RACE_FISH,ATTRIBUTE_WATER,POS_FACEUP_DEFENSE) end
	-- 设置产生1只衍生物的操作信息（CATEGORY_TOKEN）。
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 设置特殊召唤1只怪兽的操作信息（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- ①效果的处理函数：若己方怪兽区有空位且满足守备表示特殊召唤条件，则生成并以守备表示特殊召唤1只「神龙衍生物」。
function c89907227.tkop(e,tp,eg,ep,ev,re,r,rp)
	-- 若己方怪兽区已无空位，则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 再次检查己方玩家是否能以表侧守备表示特殊召唤「神龙衍生物」。
	if Duel.IsPlayerCanSpecialSummonMonster(tp,89907228,0,TYPES_TOKEN_MONSTER,3300,3000,10,RACE_FISH,ATTRIBUTE_WATER,POS_FACEUP_DEFENSE) then
		-- 创建1只「神龙衍生物」（89907228）。
		local token=Duel.CreateToken(tp,89907228)
		-- 将「神龙衍生物」以表侧守备表示特殊召唤到己方场上。
		Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
-- ②效果的发动条件函数：检查当前是否为对方回合且自己场上没有衍生物。
function c89907227.tkcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家为对方（1-tp）且己方场上不存在任何衍生物（not aux.tkfcon(e,tp)）。
	return Duel.IsTurnPlayer(1-tp) and not aux.tkfcon(e,tp)
end
-- ②效果的处理函数：若己方怪兽区有空位且满足特殊召唤条件，则生成并以表侧表示（攻守自选）特殊召唤1只「神龙衍生物」。
function c89907227.tkop2(e,tp,eg,ep,ev,re,r,rp)
	-- 若己方怪兽区已无空位，则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 再次检查己方玩家是否能以表侧表示特殊召唤「神龙衍生物」（未限定守备表示）。
	if Duel.IsPlayerCanSpecialSummonMonster(tp,89907228,0,TYPES_TOKEN_MONSTER,3300,3000,10,RACE_FISH,ATTRIBUTE_WATER) then
		-- 创建1只「神龙衍生物」（89907228）。
		local token=Duel.CreateToken(tp,89907228)
		-- 将「神龙衍生物」以表侧表示特殊召唤到己方场上。
		Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ③效果的发动条件函数：检查自身是否原本在己方怪兽区被对方效果破坏送去墓地，且当前自己场上有「神龙衍生物」存在。
function c89907227.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_DESTROY) and rp==1-tp and c:IsReason(REASON_EFFECT)
		and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp)
		-- 检查自己场上是否存在卡号为89907228（「神龙衍生物」）的卡。
		and Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_ONFIELD,0,1,nil,89907228)
end
-- ③效果的目标函数：检查己方怪兽区是否有空位且自身能否特殊召唤，并设置操作信息。注意：第77行存在YGO311缺陷，详见第28条注释。
function c89907227.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 【脚本缺陷/YGO311】关联效果的spop仅以守备表示（POS_FACEUP_DEFENSE）特殊召唤自身，但此处IsCanBeSpecialSummoned省略了第6参数sumpos（默认POS_FACEUP，包含攻击表示）。影响：在连接怪兽或表示形式封锁（如禁止守备表示特殊召唤）下会误判为可以发动，实际处理时可能无法守备表示特殊召唤。正确写法：and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE) end。
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置特殊召唤自身的操作信息（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ③效果的处理函数：若自身仍在墓地且与效果保持联系，则将其守备表示特殊召唤到己方场上。
function c89907227.spop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 将这张卡以表侧守备表示特殊召唤到己方场上。
		Duel.SpecialSummon(e:GetHandler(),0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end

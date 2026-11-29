--アマゾネスの剣聖
local s,id,o=GetID()
-- 卡片初始化函数，设定融合召唤手续并注册特召效果 e1、战破抽卡效果 e2 及解放怪兽无效效果 e3。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 为该融合怪兽设置融合召唤条件：需要2只「亚马逊」融合怪兽素材。
	aux.AddFusionProcFunRep(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0x4),2,true)
	-- ①：这张卡融合召唤成功的场合才能发动。从卡组把1只4星以下的「亚马逊」怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：自己的「亚马逊」怪兽战斗破坏对方怪兽时才能发动。自己抽1张。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_DESTROYED)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.drcon)
	e2:SetTarget(s.drtg)
	e2:SetOperation(s.drop)
	c:RegisterEffect(e2)
	-- ③：自己·对方回合，把自己场上1只怪兽解放，以场上1只表侧表示的效果怪兽为对象才能发动。那只怪兽的攻击力下降500，效果无效化。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_DISABLE+CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetHintTiming(TIMING_DAMAGE_STEP,TIMINGS_CHECK_MONSTER+TIMING_DAMAGE_STEP)
	e3:SetCountLimit(1,id+o)
	-- 设置效果 e3 的伤害步骤条件限制（伤害步骤中只能在伤害计算前发动）。
	e3:SetCondition(aux.dscon)
	e3:SetCost(s.discost)
	e3:SetTarget(s.distg)
	e3:SetOperation(s.disop)
	c:RegisterEffect(e3)
end
-- 效果 e1 的发动条件函数，确认这张卡是以融合召唤方式特殊召唤上场的。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
-- 过滤函数，筛选4星以下的「亚马逊」怪兽且可被特殊召唤。
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x4) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果 e1 的目标检查函数，确认己方怪兽区有空位且卡组存在符合条件的「亚马逊」怪兽。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否存在空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己卡组是否存在满足 s.spfilter 的可特殊召唤怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置操作信息，声明将从自己卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果 e1 的处理函数，确认有空位后从卡组选1只4星以下「亚马逊」怪兽表侧表示特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 再次检查自己怪兽区是否有空位，若无空位则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送提示消息，提示选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组选择1只满足 s.spfilter 的怪兽。
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤函数，判断被战斗破坏的卡原本是否由对方控制且将其破坏的战斗怪兽是自己表侧表示的「亚马逊」怪兽（包括破坏后已离场的情况）。
function s.egfilter(c,tp)
	if not c:IsPreviousControler(1-tp) then return false end
	local bc=c:GetReasonCard()
	if not bc then return false end
	if bc:IsRelateToBattle() then
		return bc:IsFaceup() and bc:IsLocation(LOCATION_MZONE) and bc:IsControler(tp)
			and bc:IsType(TYPE_MONSTER) and bc:IsSetCard(0x4)
	else
		return bc:GetPreviousPosition()&POS_FACEUP>0 and bc:GetPreviousLocation()&LOCATION_MZONE==LOCATION_MZONE and bc:IsPreviousControler(tp)
			and bc:GetPreviousTypeOnField()&TYPE_MONSTER==TYPE_MONSTER and bc:IsPreviousSetCard(0x4)
	end
end
-- 效果 e2 的发动条件函数，检查被战破的卡片组中是否存在符合 s.egfilter 条件的怪兽。
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.egfilter,1,nil,tp)
end
-- 效果 e2 的对象与操作信息设置函数，确认自己可以抽1张卡并记录对象玩家与抽卡数量。
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否处于可以效果抽1张卡的状态。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为发动方自身。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数量）设置为1。
	Duel.SetTargetParam(1)
	-- 设置操作信息，声明自己将抽1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 效果 e2 的处理函数，令对象玩家抽取指定数量的卡片。
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家与抽卡数量。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让对象玩家以效果原因抽取指定数量的卡片。
	Duel.Draw(p,d,REASON_EFFECT)
end
-- 过滤函数，筛选场上表侧表示的效果怪兽。
function s.disfilter(c)
	return c:IsFaceup() and c:IsAllTypes(TYPE_EFFECT+TYPE_MONSTER)
end
-- 代价过滤函数，检查解放卡片 c 后场上是否仍存在其他可作为 s.disfilter 对象的怪兽。
function s.cfilter(c,tp)
	-- 判断除卡片 c 之外双方怪兽区是否还存在至少1只表侧表示的效果怪兽作为对象。
	return Duel.IsExistingTarget(s.disfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,c)
end
-- 效果 e3 的代价函数，检查并选择解放自己场上1只符合 s.cfilter 条件的怪兽作为发动代价。
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在满足 s.cfilter 的可解放怪兽。
	if chk==0 then return Duel.CheckReleaseGroup(tp,s.cfilter,1,nil,tp) end
	-- 让玩家从自己场上选择1只满足条件的怪兽用于解放。
	local rg=Duel.SelectReleaseGroup(tp,s.cfilter,1,1,nil,tp)
	-- 将选择的怪兽以代价原因解放。
	Duel.Release(rg,REASON_COST)
end
-- 效果 e3 的对象选择函数，检查并选择场上1只表侧表示效果怪兽作为目标并登记无效信息。
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.disfilter(chkc) end
	-- 检查双方怪兽区是否存在可被选为对象的表侧表示效果怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.disfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向自己发送提示消息，提示选择要无效效果的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 从双方怪兽区选择1只满足 s.disfilter 的怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,s.disfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息，声明将使对象怪兽的效果无效。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- 效果 e3 的处理函数，使仍表侧且与连锁相关的对象怪兽攻击力下降500，若可被无效则使效果无效化。
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时选择的唯一目标怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToChain() then
		-- 作为对象的怪兽的攻击力下降500。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(-500)
		tc:RegisterEffect(e1)
		if tc:IsCanBeDisabledByEffect(e,true) then
			-- 使与对象怪兽相关的当前连锁效果一并无效化。
			Duel.NegateRelatedChain(tc,RESET_TURN_SET)
			-- 作为对象的怪兽的永续效果无效化（离场或变成里侧表示时重置）。
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_DISABLE)
			e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e2)
			-- 作为对象的怪兽的发动效果与诱发效果无效化（变成里侧表示或离场时重置）。
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_DISABLE_EFFECT)
			e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e3:SetValue(RESET_TURN_SET)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e3)
		end
	end
end

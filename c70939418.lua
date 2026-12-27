--SR－OMKガム
-- 效果：
-- ①：自己·对方的战斗阶段自己因战斗·效果受到伤害的场合才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡的效果让这张卡特殊召唤成功的战斗阶段才能发动。只用包含这张卡的自己场上的风属性怪兽为同调素材作同调召唤。
-- ③：这张卡作为同调素材送去墓地的场合才能发动。自己卡组最上面的卡送去墓地，那张卡是「疾行机人」怪兽的场合，这张卡为同调素材的同调怪兽的攻击力上升1000。
function c70939418.initial_effect(c)
	-- ①：自己·对方的战斗阶段自己因战斗·效果受到伤害的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(70939418,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL+EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_DAMAGE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c70939418.spcon)
	e1:SetTarget(c70939418.sptg)
	e1:SetOperation(c70939418.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡的效果让这张卡特殊召唤成功的战斗阶段才能发动。只用包含这张卡的自己场上的风属性怪兽为同调素材作同调召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(70939418,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(TIMING_BATTLE_STEP_END+TIMING_BATTLE_END)
	e2:SetCondition(c70939418.sccon)
	e2:SetTarget(c70939418.sctg)
	e2:SetOperation(c70939418.scop)
	c:RegisterEffect(e2)
	-- ③：这张卡作为同调素材送去墓地的场合才能发动。自己卡组最上面的卡送去墓地，那张卡是「疾行机人」怪兽的场合，这张卡为同调素材的同调怪兽的攻击力上升1000。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(70939418,2))
	e3:SetCategory(CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BE_MATERIAL)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCondition(c70939418.ddcon)
	e3:SetTarget(c70939418.ddtg)
	e3:SetOperation(c70939418.ddop)
	c:RegisterEffect(e3)
	-- 为这张卡和效果e3建立素材与同调怪兽（ReasonCard）的关联关系，确保作为同调素材送去墓地后e3仍可正确关联该同调怪兽
	aux.CreateMaterialReasonCardRelation(c,e3)
end
-- 效果e1的发动条件：检查当前是否处于战斗阶段（含战斗阶段开始至结束），且受到伤害的是自己（ep==tp），伤害原因为战斗或效果
function c70939418.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前阶段是否位于PHASE_BATTLE_START与PHASE_BATTLE之间（即战斗阶段内）
	return Duel.GetCurrentPhase()>=PHASE_BATTLE_START and Duel.GetCurrentPhase()<=PHASE_BATTLE
		and ep==tp and bit.band(r,REASON_BATTLE+REASON_EFFECT)~=0
end
-- 效果e1的发动条件检查：确认自己主要怪兽区有空位且这张卡可以被当前效果特殊召唤
function c70939418.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否至少有1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计特殊召唤这张卡本身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果e1的处理函数：若此卡仍与效果关联则表侧表示特殊召唤，成功后注册持续至战斗阶段结束的标记用于解锁②效果
function c70939418.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡表侧表示特殊召唤到自己场上，并判断是否成功
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		c:RegisterFlagEffect(70939418,RESET_EVENT+0x1ec0000+RESET_PHASE+PHASE_BATTLE,0,1)
	end
end
-- 效果e2的发动条件：检查这张卡是否带有由①效果特殊召唤成功时注册的标记（仅限当次战斗阶段有效）
function c70939418.sccon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(70939418)~=0
end
-- 过滤函数mfilter：筛选场上表侧表示的风属性怪兽，作为②效果限定使用的同调素材范围
function c70939418.mfilter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_WIND)
end
-- 效果e2的对象与操作信息函数：确认自身未处于正在连锁的状态，且额外卡组存在可以只用包含自身在内的风属性怪兽作为素材进行同调召唤的怪兽
function c70939418.sctg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local c=e:GetHandler()
		-- 获取自己场上所有表侧表示的风属性怪兽组成素材组mg
		local mg=Duel.GetMatchingGroup(c70939418.mfilter,tp,LOCATION_MZONE,0,nil)
		return not c:IsStatus(STATUS_CHAINING)
			-- 检查额外卡组是否存在至少1只以自身（c）为调整、限定素材组为mg时可同调召唤的怪兽
			and Duel.IsExistingMatchingCard(Card.IsSynchroSummonable,tp,LOCATION_EXTRA,0,1,nil,c,mg)
	end
	-- 设置操作信息：预计从额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果e2的处理函数：确认自身仍在自己控制下且表侧表示后，从额外卡组筛选可用风属性怪兽（含自身）同调召唤的怪兽，由玩家选择1只进行同调召唤
function c70939418.scop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsControler(1-tp) or not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	-- 重新获取自己场上所有表侧表示的风属性怪兽组成素材组mg
	local mg=Duel.GetMatchingGroup(c70939418.mfilter,tp,LOCATION_MZONE,0,nil)
	-- 获取额外卡组中所有可用自身和mg同调召唤的怪兽集合g
	local g=Duel.GetMatchingGroup(Card.IsSynchroSummonable,tp,LOCATION_EXTRA,0,nil,c,mg)
	if g:GetCount()>0 then
		-- 向自己玩家发送提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 让玩家对选择的同调怪兽执行以c为调整、限定素材组mg的同调召唤手续
		Duel.SynchroSummon(tp,sg:GetFirst(),c,mg)
	end
end
-- 效果e3的触发条件：检查这张卡是否作为同调素材送去了墓地
function c70939418.ddcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLocation(LOCATION_GRAVE) and r==REASON_SYNCHRO
end
-- 效果e3的发动条件检查：取得同调召唤出的怪兽rc，确认自己能从卡组顶将1张卡送去墓地且rc仍与效果关联并表侧表示
function c70939418.ddtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local rc=e:GetHandler():GetReasonCard()
	-- 检查自己玩家是否能将卡组最上面的1张卡送去墓地
	if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,1)
		and rc:IsRelateToEffect(e) and rc:IsFaceup() end
	-- 将同调怪兽rc设为连锁关联对象（非取对象，用于处理时校验联系）
	Duel.SetTargetCard(rc)
	-- [真实缺陷/YGO316] 设置操作信息声明了CATEGORY_DECKDES（预计从自己卡组顶将1张卡送去墓地），但效果e3的SetCategory仅写了CATEGORY_ATKCHANGE，漏标了CATEGORY_DECKDES，可能导致依赖GetCategory检测堆墓分类的卡片或AI无法识别本效果含卡组送墓处理。正确做法是将e3:SetCategory改为CATEGORY_DECKDES+CATEGORY_ATKCHANGE
	Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,1)
end
-- 效果e3的处理函数：将自己卡组最上面的1张卡送去墓地，若那张卡是「疾行机人」怪兽且顺利进入墓地，则使作为同调素材关联的同调怪兽攻击力上升1000
function c70939418.ddop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果原因将自己卡组最上面的1张卡送去墓地，若实际送去数量为0则结束处理
	if Duel.DiscardDeck(tp,1,REASON_EFFECT)==0 then return end
	-- 获取刚才从卡组送去墓地的那1张卡tc
	local tc=Duel.GetOperatedGroup():GetFirst()
	if tc and tc:IsSetCard(0x2016) and tc:IsType(TYPE_MONSTER) and tc:IsLocation(LOCATION_GRAVE) then
		-- 获取在ddtg中记录的关联同调怪兽sync
		local sync=Duel.GetFirstTarget()
		if not sync:IsRelateToChain() or sync:IsFacedown() then return end
		local c=e:GetHandler()
		-- 这张卡为同调素材的同调怪兽的攻击力上升1000。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(1000)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		sync:RegisterEffect(e1)
	end
end

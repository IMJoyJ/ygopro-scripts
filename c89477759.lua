--CNo.1000 夢幻虚神ヌメロニアス
-- 效果：
-- 12星怪兽×5
-- ①：双方回合1次，把这张卡1个超量素材取除才能发动。选场上1只其他怪兽破坏。
-- ②：战斗阶段结束时发动。场上的其他怪兽全部破坏。那之后，可以从对方墓地选1只怪兽守备表示特殊召唤。
-- ③：持有超量素材的这张卡被对方的效果破坏送去墓地的场合才能发动。从额外卡组把1只「混沌虚数No.1000 梦幻虚光神 原数天灵·原数天地」特殊召唤，把这张卡作为那超量素材。
function c89477759.initial_effect(c)
	-- 定义超量召唤素材要求：12星怪兽×5
	aux.AddXyzProcedure(c,nil,12,5)
	c:EnableReviveLimit()
	-- ①：双方回合1次，把这张卡1个超量素材取除才能发动。选场上1只其他怪兽破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(89477759,0))  --"选场上1只其他怪兽破坏"
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCost(c89477759.descost1)
	e1:SetTarget(c89477759.destg1)
	e1:SetOperation(c89477759.desop1)
	c:RegisterEffect(e1)
	-- ②：战斗阶段结束时发动。场上的其他怪兽全部破坏。那之后，可以从对方墓地选1只怪兽守备表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY+CATEGORY_GRAVE_SPSUMMON)
	e2:SetDescription(aux.Stringid(89477759,1))  --"场上的其他怪兽全部破坏"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_PHASE+PHASE_BATTLE)
	e2:SetCountLimit(1)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(c89477759.destg2)
	e2:SetOperation(c89477759.desop2)
	c:RegisterEffect(e2)
	-- ③：持有超量素材的这张卡被对方的效果破坏送去墓地的场合才能发动。从额外卡组把1只「混沌虚数No.1000 梦幻虚光神 原数天灵·原数天地」特殊召唤，把这张卡作为那超量素材。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(89477759,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCondition(c89477759.spcon)
	e3:SetTarget(c89477759.sptg)
	e3:SetOperation(c89477759.spop)
	c:RegisterEffect(e3)
end
-- 登记该怪兽为「No.」1000号（混沌No.1000）
aux.xyz_number[89477759]=1000
-- ①效果代价函数：检查并从这张卡上取除1个超量素材
function c89477759.descost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ①效果发动目标设定：确认场上存在本卡以外的其他怪兽，并登记破坏1只怪兽的操作信息
function c89477759.destg1(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认双方怪兽区是否存在至少1只除这张卡以外的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler()) end
	-- 获取双方怪兽区除这张卡以外的所有怪兽作为预计破坏集合
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,e:GetHandler())
	-- 登记本次发动将破坏1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ①效果结算函数：不取对象从场上选1只除本卡外的怪兽并破坏
function c89477759.desop1(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家提示选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让发动玩家从双方怪兽区选择1只除这张卡以外的怪兽（若本卡已离场则不排除任何卡）
	local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,aux.ExceptThisCard(e))
	if g:GetCount()>0 then
		-- 对被选中将要破坏的怪兽进行提示选择动画
		Duel.HintSelection(g)
		-- 以效果原因破坏选中的怪兽
		Duel.Destroy(g,REASON_EFFECT)
	end
end
-- ②效果发动目标设定（必发）：获取场上其他怪兽并登记全部破坏的操作信息（未登记对方墓地特召操作信息）
function c89477759.destg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取双方怪兽区除这张卡以外的全部怪兽
	local sg=Duel.GetMatchingGroup(nil,tp,LOCATION_MZONE,LOCATION_MZONE,e:GetHandler())
	-- 登记本次发动将破坏场上其他全部怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- ②效果墓地苏生候选过滤函数：检查怪兽是否可以在自己场上表侧守备表示特殊召唤
function c89477759.spfilter2(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ②效果结算函数：破坏场上其他全部怪兽；若有怪兽被破坏且自己怪兽区有空位，可从对方墓地选1只怪兽守备表示特殊召唤
function c89477759.desop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方怪兽区除这张卡以外的全部怪兽（若本卡已离场则不排除任何卡）
	local dg=Duel.GetMatchingGroup(nil,tp,LOCATION_MZONE,LOCATION_MZONE,aux.ExceptThisCard(e))
	-- 破坏场上其他全部怪兽，并判断是否成功破坏至少1只且自己怪兽区仍有空位
	if Duel.Destroy(dg,REASON_EFFECT)>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 【真实缺陷/YGO384】从对方墓地筛选可特殊召唤怪兽时漏用 `aux.NecroValleyFilter`（且对应 `destg2` 未登记墓地 `SetOperationInfo`）。实际影响：即使场上存在「王家长眠之谷」，结算仍可能错误地从对方墓地选出并特殊召唤怪兽。正确写法：因苏生为破坏后的可选追加处理，应在筛选处套用 `aux.NecroValleyFilter(c89477759.spfilter2)` 以拦截王谷影响（避免在 destg2 强行登记墓地操作信息导致破坏部分也被王谷连带无效）。
		local g=Duel.GetMatchingGroup(c89477759.spfilter2,tp,0,LOCATION_GRAVE,nil,e,tp)
		-- 若对方墓地存在可特召怪兽，询问玩家是否从对方墓地选1只怪兽特殊召唤
		if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(89477759,3)) then  --"是否从对方墓地选怪兽特殊召唤？"
			-- 插入效果中断，使破坏与后续从墓地特殊召唤视为不同时处理
			Duel.BreakEffect()
			-- 向发动玩家提示选择要特殊召唤的怪兽
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 将选中的对方墓地怪兽以表侧守备表示特殊召唤到自己场上
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
		end
	end
end
-- ③效果发动条件：这张卡从怪兽区被对方的效果破坏送去墓地，且送墓前在场上持有超量素材、原控制者为自己
function c89477759.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:GetPreviousOverlayCountOnField()>0 and c:IsPreviousLocation(LOCATION_MZONE)
		and rp==1-tp and c:IsReason(REASON_EFFECT) and c:IsReason(REASON_DESTROY) and c:IsPreviousControler(tp)
end
-- ③效果额外卡组特召过滤函数：检查是否为「混沌虚数No.1000 梦幻虚光神 原数天灵·原数天地」且可从额外卡组特殊召唤并有可用位置
function c89477759.spfilter(c,e,tp)
	return c:IsCode(15862758) and c:IsType(TYPE_XYZ) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查把该怪兽从额外卡组特殊召唤时自己场上是否有可用怪兽区格子
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- ③效果发动目标设定：确认额外卡组存在对应目标且自身可作为超量素材，登记特召与离墓操作信息
function c89477759.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认额外卡组存在可特殊召唤的「混沌虚数No.1000 梦幻虚光神 原数天灵·原数天地」
	if chk==0 then return Duel.IsExistingMatchingCard(c89477759.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
		and e:GetHandler():IsCanOverlay() end
	-- 登记本次发动将从额外卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	-- 登记本次发动将把墓地的本卡作为超量素材移离墓地的操作信息
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
end
-- ③效果结算函数：从额外卡组选1只「混沌虚数No.1000 梦幻虚光神 原数天灵·原数天地」特殊召唤，再将仍与效果有联系的本卡叠放为其超量素材
function c89477759.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家提示选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动玩家从额外卡组选择1只可特殊召唤的「混沌虚数No.1000 梦幻虚光神 原数天灵·原数天地」
	local g=Duel.SelectMatchingCard(tp,c89477759.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if tc then
		-- 将选中的怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		local c=e:GetHandler()
		if c:IsRelateToEffect(e) then
			-- 将墓地的这张卡叠放作为所特殊召唤怪兽的超量素材
			Duel.Overlay(tc,Group.FromCards(c))
		end
	end
end

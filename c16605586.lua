--D-HERO ディナイアルガイ
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次，②的效果在决斗中只能使用1次。
-- ①：这张卡召唤·特殊召唤的场合才能发动。选自己的卡组·墓地·除外状态的1只「命运英雄」怪兽在卡组最上面放置。
-- ②：这张卡在墓地存在，自己的场上或墓地有「命运英雄 否定人」以外的「命运英雄」怪兽存在的场合才能发动。这张卡特殊召唤。
function c16605586.initial_effect(c)
	-- ①：这张卡召唤·特殊召唤的场合才能发动。选自己的卡组·墓地·除外状态的1只「命运英雄」怪兽在卡组最上面放置。【缺陷】e1:SetCategory仅设了CATEGORY_GRAVE_ACTION，漏写了CATEGORY_TODECK，而第53行实际调用了Duel.SendtoDeck将墓地/除外区怪兽放回卡组顶端，会导致按分类检测回卡组的效果漏判
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(16605586,0))
	e1:SetCategory(CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,16605586)
	e1:SetTarget(c16605586.tdtg)
	e1:SetOperation(c16605586.tdop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：这张卡在墓地存在，自己的场上或墓地有「命运英雄 否定人」以外的「命运英雄」怪兽存在的场合才能发动。这张卡特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(16605586,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,16605587+EFFECT_COUNT_CODE_DUEL)
	e3:SetCondition(c16605586.spcon)
	e3:SetTarget(c16605586.sptg)
	e3:SetOperation(c16605586.spop)
	c:RegisterEffect(e3)
end
-- 效果①的筛选器：判定卡是否为「命运英雄」怪兽，除外区时须表侧表示，卡组时须卡组至少有2张卡
function c16605586.tdfilter(c,tp)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0xc008)
		and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
		-- 排除在卡组仅剩1张卡时仍选择卡组内卡片（此时该卡已在卡组最上面无意义）
		and (not c:IsLocation(LOCATION_DECK) or Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>1)
end
-- 效果①的目标函数：检查自己的卡组·墓地·除外区是否存在满足条件的「命运英雄」怪兽
function c16605586.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 检查自己卡组·墓地·除外区中是否存在至少1只满足条件的「命运英雄」怪兽
		return Duel.IsExistingMatchingCard(c16605586.tdfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,tp)
	end
end
-- 效果①的处理：先默认选择范围为墓地+除外区；若墓地·除外区无合法卡（受王谷过滤后）或卡组有可选卡且玩家选择从卡组选，则将卡组并入选择范围
function c16605586.tdop(e,tp,eg,ep,ev,re,r,rp)
	local loc=LOCATION_GRAVE+LOCATION_REMOVED
	-- 检查墓地与除外区（经王家长眠之谷过滤后）是否不存在满足条件的「命运英雄」怪兽
	if not Duel.IsExistingMatchingCard(aux.NecroValleyFilter(c16605586.tdfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,tp)
		-- 或者检查卡组中是否存在满足条件的「命运英雄」怪兽
		or Duel.IsExistingMatchingCard(c16605586.tdfilter,tp,LOCATION_DECK,0,1,nil,tp)
			-- 并询问玩家是否要将卡组也加入选择范围（即从卡组选择放置到最上面的卡）
			and Duel.SelectYesNo(tp,aux.Stringid(16605586,3)) then  --"放置在卡组最上面的卡是否要从卡组选择？"
		loc=loc+LOCATION_DECK
	end
	-- 向玩家发送提示消息：请选择要放置到卡组最上面的卡
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(16605586,2))  --"请选择要放置到卡组最上面的卡"
	-- 让玩家从最终确定的区域（loc）中选择1只受王谷过滤后仍合法的「命运英雄」怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c16605586.tdfilter),tp,loc,0,1,1,nil,tp)
	local tc=g:GetFirst()
	if tc then
		if not tc:IsLocation(LOCATION_DECK) then
			-- 若选中的卡不在卡组中，则以效果原因将其放置到卡组最上面。【缺陷】e1:SetCategory未包含CATEGORY_TODECK（仅写了CATEGORY_GRAVE_ACTION），此处实际调用Duel.SendtoDeck(tc,nil,SEQ_DECKTOP,REASON_EFFECT)属于漏标分类
			Duel.SendtoDeck(tc,nil,SEQ_DECKTOP,REASON_EFFECT)
		end
		if loc&LOCATION_DECK>0 then
			-- 若选择范围包含卡组，则洗切自己卡组（防止通过查看卡组获知牌序）
			Duel.ShuffleDeck(tp)
		end
		if tc:IsLocation(LOCATION_DECK) then
			-- 若选中的卡已在卡组中，将其移动至卡组最上面
			Duel.MoveSequence(tc,SEQ_DECKTOP)
			-- 向双方确认自己卡组最上面的1张卡（即刚刚放置的「命运英雄」怪兽）
			Duel.ConfirmDecktop(tp,1)
		end
	end
end
-- 效果②的条件筛选器：判定卡是否为表侧表示且卡名不是「命运英雄 否定人」的「命运英雄」怪兽
function c16605586.cfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c:IsSetCard(0xc008) and not c:IsCode(16605586)
end
-- 效果②的发动条件：检查自己场上或墓地是否存在除本卡名外的「命运英雄」怪兽
function c16605586.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区与墓地中是否存在至少1只符合条件的其他「命运英雄」怪兽
	return Duel.IsExistingMatchingCard(c16605586.cfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil)
end
-- 效果②的目标函数：检查自己主怪兽区有空位且墓地中的本卡可被特殊召唤
function c16605586.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置本次连锁特殊召唤本卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果②的处理：若本卡仍在墓地且与效果有联系，将其表侧特殊召唤到自己场上
function c16605586.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将本卡以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end

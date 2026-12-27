--クロス・ポーター
-- 效果：
-- ①：以自己场上1只怪兽为对象才能发动。那只自己怪兽送去墓地，从手卡把1只「新空间侠」怪兽特殊召唤。
-- ②：这张卡被送去墓地时才能发动。从卡组把1只「新空间侠」怪兽加入手卡。
function c73146473.initial_effect(c)
	-- ①：以自己场上1只怪兽为对象才能发动。那只自己怪兽送去墓地，从手卡把1只「新空间侠」怪兽特殊召唤。【真实缺陷/YGO402】：e1:SetCategory仅设置了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_TOGRAVE（尽管下文SetOperationInfo与Operation均执行送墓），会导致依赖IsHasCategory检测送墓分类的效果或AI无法正确识别，应改为CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(73146473,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c73146473.sptg)
	e1:SetOperation(c73146473.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡被送去墓地时才能发动。从卡组把1只「新空间侠」怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(73146473,1))  --"检索"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetTarget(c73146473.thtg)
	e2:SetOperation(c73146473.thop)
	c:RegisterEffect(e2)
end
-- 过滤作为送墓对象的自己场上怪兽：只要自己怪兽区仍有空位（ft>0），或该怪兽位于主要怪兽区（序号<5，送墓后可腾出可用格子），即满足条件。
function c73146473.cfilter(c,ft)
	return ft>0 or c:GetSequence()<5
end
-- 过滤要从手卡特殊召唤的「新空间侠」怪兽（字段0x1f）且必须能正常特殊召唤。
function c73146473.filter(c,e,tp)
	return c:IsSetCard(0x1f) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的发动对象判定与连锁信息设置函数。
function c73146473.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取自己场上可用的主要怪兽区空位数量。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c73146473.cfilter(chkc,ft) end
	-- 检查发动时自己场上空位+腾格条件（ft>-1）以及是否存在可作为对象的自己怪兽。
	if chk==0 then return ft>-1 and Duel.IsExistingTarget(c73146473.cfilter,tp,LOCATION_MZONE,0,1,nil,ft)
		-- 检查自己手卡是否存在至少1只可特殊召唤的「新空间侠」怪兽。
		and Duel.IsExistingMatchingCard(c73146473.filter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 提示自己选择要送去墓地的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己场上选择1只满足条件的怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c73146473.cfilter,tp,LOCATION_MZONE,0,1,1,nil,ft)
	-- 设置操作信息：预计将所选的1只对象怪兽送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
	-- 设置操作信息：预计从自己手卡特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ①效果的处理函数：将对象怪兽送去墓地，若成功进入墓地且自己怪兽区有空位，则从手卡特殊召唤1只「新空间侠」怪兽。
function c73146473.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	-- 将对象怪兽以效果原因送去墓地。【真实缺陷/YGO402】：e1的Operation在此处无条件调用了Duel.SendtoGrave且sptg中已设置CATEGORY_TOGRAVE操作信息，但e1:SetCategory未包含CATEGORY_TOGRAVE，会导致依赖效果分类检测的逻辑无法识别该送墓效果，应补充CATEGORY_TOGRAVE。
	Duel.SendtoGrave(tc,REASON_EFFECT)
	-- 若对象怪兽没有实际进入墓地，或此时自己怪兽区已无可用空位，则中止后续特殊召唤。
	if not tc:IsLocation(LOCATION_GRAVE) or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 提示自己选择要特殊召唤的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡选择1只可特殊召唤的「新空间侠」怪兽。
	local g=Duel.SelectMatchingCard(tp,c73146473.filter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤卡组中可加入手卡的「新空间侠」怪兽（字段0x1f、怪兽卡且能加入手卡）。
function c73146473.sfilter(c)
	return c:IsSetCard(0x1f) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ②效果的发动条件与操作信息设置函数。
function c73146473.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否存在至少1只可加入手卡的「新空间侠」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c73146473.sfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：预计从自己卡组把1只怪兽加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理函数：从卡组检索1只「新空间侠」怪兽加入手卡并给对方确认。
function c73146473.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示自己选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1只满足条件的「新空间侠」怪兽。
	local g=Duel.SelectMatchingCard(tp,c73146473.sfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将所选怪兽以效果原因加入持有者手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方展示加入手卡的卡片进行确认。
		Duel.ConfirmCards(1-tp,g)
	end
end

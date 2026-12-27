--ネクロ・シンクロン
-- 效果：
-- 这个卡名的②③的效果1回合各能使用1次。
-- ①：这张卡的卡名只要在场上·墓地存在当作「鲜花同调士」使用。
-- ②：以这张卡以外的自己场上1只表侧表示怪兽为对象才能发动。那只怪兽的等级直到回合结束时上升2星。
-- ③：这张卡作为风属性同调怪兽的同调素材送去墓地的场合才能发动。从卡组把1只植物族·1星怪兽特殊召唤。
function c48421595.initial_effect(c)
	-- ①：这张卡的卡名只要在场上·墓地存在当作「鲜花同调士」（19642774）使用
	aux.EnableChangeCode(c,19642774,LOCATION_MZONE+LOCATION_GRAVE)
	-- 这个卡名的②的效果1回合只能使用1次。②：以这张卡以外的自己场上1只表侧表示怪兽为对象才能发动。那只怪兽的等级直到回合结束时上升2星。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(48421595,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,48421595)
	e1:SetTarget(c48421595.lvltg)
	e1:SetOperation(c48421595.lvlop)
	c:RegisterEffect(e1)
	-- 这个卡名的③的效果1回合只能使用1次。③：这张卡作为风属性同调怪兽的同调素材送去墓地的场合才能发动。从卡组把1只植物族·1星怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(48421595,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_BE_MATERIAL)
	e2:SetCountLimit(1,48421596)
	e2:SetCondition(c48421595.spcon)
	e2:SetTarget(c48421595.sptg)
	e2:SetOperation(c48421595.spop)
	c:RegisterEffect(e2)
end
-- ②效果的对象处理函数：校验转对象时的chkc合法性、发动条件并选择1只这张卡以外的自己场上表侧表示怪兽作为对象
function c48421595.lvltg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷 / YGO304】对象转移校验 `if chkc then` 漏写了自身排除条件（`chkc~=e:GetHandler()`），而同函数第32行与第34行的 IsExistingTarget / SelectTarget 均排除了 `e:GetHandler()`。暗迁士等转移对象效果可能将对象转移到本卡自身，违背卡文「以这张卡以外的自己场上1只表侧表示怪兽为对象」。正确写法应改为 `return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() and chkc:IsControler(tp) and chkc~=e:GetHandler()`
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() and chkc:IsControler(tp) end
	-- 检查自己怪兽区是否存在至少1只除这张卡自身以外的表侧表示怪兽可作为对象
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 提示玩家选择表侧表示的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从自己怪兽区选择1只除这张卡自身以外的表侧表示怪兽作为对象
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- ②效果的效果处理函数：获取对象怪兽并赋予其等级直到回合结束时上升2星的单一效果
function c48421595.lvlop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 那只怪兽的等级直到回合结束时上升2星
		local e1=Effect.CreateEffect(c)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(2)
		tc:RegisterEffect(e1)
	end
end
-- ③效果的发动条件函数：检查这张卡是否在墓地、是否因同调召唤作为素材送墓，且作为素材召唤的同调怪兽为风属性
function c48421595.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_GRAVE) and r==REASON_SYNCHRO and c:GetReasonCard():IsAttribute(ATTRIBUTE_WIND)
end
-- ③效果的特殊召唤过滤器：筛选卡组中1星、植物族且可以被此效果正常特殊召唤的怪兽
function c48421595.spfilter(c,e,tp)
	return c:IsLevel(1) and c:IsRace(RACE_PLANT) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的对象与发动条件检查函数：检查己方怪兽区有空位且卡组存在符合条件的怪兽，并设置操作信息
function c48421595.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并且检查卡组中是否存在至少1只1星植物族且可特殊召唤的怪兽
		and Duel.IsExistingMatchingCard(c48421595.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置连锁操作信息：预计从自己卡组特殊召唤1只怪兽（不取对象）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ③效果的效果处理函数：再次确认空位后从卡组选择1只1星植物族怪兽表侧表示特殊召唤
function c48421595.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时若自己怪兽区没有空位则直接结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then return end
	-- 提示玩家选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从卡组选择1只符合条件的1星植物族怪兽
	local g=Duel.SelectMatchingCard(tp,c48421595.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选怪兽以表侧表示特殊召唤到自己怪兽区
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

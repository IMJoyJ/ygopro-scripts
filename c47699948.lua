--シンクロ・ディレンマ
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：可以从以下效果选择1个发动。
-- ●从手卡以及自己场上的表侧表示怪兽之中把1只「同调士」怪兽送去墓地才能发动。从手卡把1只怪兽特殊召唤。
-- ●以这张卡以外的自己场上1张卡为对象才能发动。那张卡破坏，从自己的手卡·墓地选原本卡名和那张卡不同的1只「同调士」怪兽特殊召唤。
function c47699948.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	-- ●从手卡以及自己场上的表侧表示怪兽之中把1只「同调士」怪兽送去墓地才能发动。从手卡把1只怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(47699948,0))  --"送去墓地并特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(1,47699948)
	e1:SetCost(c47699948.spcost)
	e1:SetTarget(c47699948.sptg1)
	e1:SetOperation(c47699948.spop1)
	c:RegisterEffect(e1)
	-- ●以这张卡以外的自己场上1张卡为对象才能发动。那张卡破坏，从自己的手卡·墓地选原本卡名和那张卡不同的1只「同调士」怪兽特殊召唤（注意sptg2中if chkc分支漏写控制者与自身排除，见id 24）。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(47699948,1))  --"破坏并特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,47699948)
	e2:SetTarget(c47699948.sptg2)
	e2:SetOperation(c47699948.spop2)
	c:RegisterEffect(e2)
end
-- 第一个分支效果的cost过滤函数：要求卡片为「同调士」怪兽（0x1017），若在怪兽区须为表侧表示，可作为cost送墓，送墓后己方怪兽区有空位且手卡存在除其自身外可特召的怪兽。
function c47699948.costfilter(c,e,tp)
	return c:IsSetCard(0x1017) and c:IsType(TYPE_MONSTER) and (c:IsFaceup() or not c:IsLocation(LOCATION_MZONE))
		-- 检查该卡可作为cost送去墓地，且该卡离开后己方怪兽区至少有1个空位（Duel.GetMZoneCount(tp,c)>0）。
		and c:IsAbleToGraveAsCost() and Duel.GetMZoneCount(tp,c)>0
		-- 检查己方手卡中是否存在除c自身外至少1只满足spfilter条件可特殊召唤的怪兽。
		and Duel.IsExistingMatchingCard(c47699948.spfilter,tp,LOCATION_HAND,0,1,c,e,tp)
end
-- 第一个分支效果的特殊召唤过滤函数：要求怪兽可被本效果正常特殊召唤。
function c47699948.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 第一个分支效果的cost函数：确认手卡或己方怪兽区存在满足costfilter条件的怪兽，选择1只并作为cost送去墓地。
function c47699948.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方手卡或怪兽区是否存在至少1只满足costfilter条件的「同调士」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c47699948.costfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil,e,tp) end
	-- 向玩家tp发送选择提示消息：请选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家tp从手卡或己方怪兽区选择1只满足costfilter条件的怪兽作为发动代价。
	local g=Duel.SelectMatchingCard(tp,c47699948.costfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 将选中的怪兽g作为发动代价（REASON_COST）送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- 第一个分支效果的target函数：cost阶段已保证有可用怪兽及格子，发动时chk==0固定返回true并登记手卡特召操作信息。
function c47699948.sptg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记本次连锁的操作信息：特殊召唤分类，不确定具体卡（nil），预计从tp手卡特殊召唤1只。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- 第一个分支效果的operation函数：若己方怪兽区有空位，则从手卡选择1只可特殊召唤的怪兽以表侧表示特殊召唤。
function c47699948.spop1(e,tp,eg,ep,ev,re,r,rp)
	-- 若处理时己方怪兽区已无空位（<1），则直接返回不执行特殊召唤。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then return end
	-- 向玩家tp发送选择提示消息：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家tp从手卡选择1只满足spfilter条件的可特殊召唤怪兽。
	local g=Duel.SelectMatchingCard(tp,c47699948.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽g以表侧表示特殊召唤到玩家tp场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 第二个分支效果的破坏对象过滤函数：记录该卡原本卡名code，要求其离开后己方怪兽区有空位且手卡·墓地存在原本卡名不同（注：spfilter2实际用IsCode判定）的「同调士」怪兽。
function c47699948.desfilter(c,e,tp)
	local code=c:GetOriginalCode()
	-- 检查该卡c离开后己方怪兽区至少有1个空位（Duel.GetMZoneCount(tp,c)>0）。
	return Duel.GetMZoneCount(tp,c)>0
		-- 检查己方手卡或墓地中是否存在至少1只满足spfilter2条件的「同调士」怪兽。
		and Duel.IsExistingMatchingCard(c47699948.spfilter2,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,code,e,tp)
end
-- 第二个分支效果的特殊召唤过滤函数：要求卡片为卡名不等于code的「同调士」怪兽且可被正常特殊召唤。
function c47699948.spfilter2(c,code,e,tp)
	return not c:IsCode(code) and c:IsSetCard(0x1017) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 第二个分支效果的target函数：校验转对象合法性（缺陷：漏写chkc:IsControler(tp)和chkc~=e:GetHandler()），检查并选择除本卡以外的己方场上1张卡作为破坏对象并登记操作信息。
function c47699948.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷/YGO304】if chkc分支既缺少己方控制者限定（chkc:IsControler(tp)），也缺少自身排除（chkc~=e:GetHandler()），与下方IsExistingTarget/SelectTarget（LOCATION_ONFIELD,0且排除e:GetHandler()）矛盾；卡文明确要求「以这张卡以外的自己场上1张卡为对象」，在暗迁士等转对象效果介入时可能非法转移到对方场上的卡或本卡自身。应改为if chkc then return chkc:IsOnField() and chkc:IsControler(tp) and chkc~=e:GetHandler() and c47699948.desfilter(chkc,e,tp) end。
	if chkc then return chkc:IsOnField() and c47699948.desfilter(chkc,e,tp) end
	-- 检查己方场上是否存在除本卡自身外至少1张满足desfilter条件的卡可作为破坏对象。
	if chk==0 then return Duel.IsExistingTarget(c47699948.desfilter,tp,LOCATION_ONFIELD,0,1,e:GetHandler(),e,tp) end
	-- 向玩家tp发送选择提示消息：请选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家tp在己方场上选择1张除本卡自身外满足desfilter条件的卡作为破坏对象。
	local g=Duel.SelectTarget(tp,c47699948.desfilter,tp,LOCATION_ONFIELD,0,1,1,e:GetHandler(),e,tp)
	-- 登记本次连锁的操作信息：破坏分类，目标为所选的1张卡g。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 登记本次连锁的操作信息：特殊召唤分类，不确定具体卡（nil），预计从tp手卡或墓地特殊召唤1只。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
-- 第二个分支效果的operation函数：若对象tc仍与效果关联则破坏之，破坏成功且己方怪兽区有空位时从手卡·墓地选1只符合条件的「同调士」怪兽特殊召唤。
function c47699948.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次效果发动时选取的破坏对象卡tc。
	local tc=Duel.GetFirstTarget()
	-- 检查对象tc仍与效果关联并将其因效果破坏（实际破坏数量不为0才继续后续处理）。
	if tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)~=0
		-- 确认破坏后己方怪兽区至少有1个空位。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向玩家tp发送选择提示消息：请选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家tp从手卡或墓地（经aux.NecroValleyFilter王谷防封锁包装）选择1只满足spfilter2条件的「同调士」怪兽。
		local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c47699948.spfilter2),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,tc:GetOriginalCode(),e,tp)
		if sg:GetCount()>0 then
			-- 将选中的怪兽sg以表侧表示特殊召唤到玩家tp场上。
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end

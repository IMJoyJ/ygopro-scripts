--超自然警戒区域
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：效果怪兽以外的怪兽表侧表示特殊召唤的场合，以对方场上1张卡为对象才能发动。那张卡破坏。
-- ②：魔法与陷阱区域的这张卡被对方的效果破坏的场合才能发动。从自己的手卡·卡组·墓地选效果怪兽以外的1只怪兽特殊召唤。
function c16165939.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：效果怪兽以外的怪兽表侧表示特殊召唤的场合，以对方场上1张卡为对象才能发动。那张卡破坏。（注：此效果SetCategory还多标了无用的CATEGORY_REMOVE；且第30行e2:SetCountLimit误覆盖了本效果的1回合1次编号，见e3处缺陷说明）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(16165939,0))  --"对方的卡破坏"
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_SZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,16165939)
	e2:SetCondition(c16165939.descon)
	e2:SetTarget(c16165939.destg)
	e2:SetOperation(c16165939.desop)
	c:RegisterEffect(e2)
	-- ②：魔法与陷阱区域的这张卡被对方的效果破坏的场合才能发动。从自己的手卡·卡组·墓地选效果怪兽以外的1只怪兽特殊召唤。（存在严重真实缺陷：第30行误写为e2:SetCountLimit(1,16165940)，导致e3完全没有1回合1次限制，且覆盖了e2的次数限制编号）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(16165939,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_DESTROYED)
	-- 【真实脚本缺陷/YGO324】此处正在配置效果e3，却复制粘贴漏改变量名误写成e2:SetCountLimit(1,16165940)！实战影响：1) e2原本的SetCountLimit(1,16165939)被覆盖为16165940；2) e3（②效果被破坏特招）完全缺失1回合1次限制，同一回合内多张被破坏可多次发动。应改为e3:SetCountLimit(1,16165940)
	e2:SetCountLimit(1,16165940)
	e3:SetCondition(c16165939.spcon)
	e3:SetTarget(c16165939.sptg)
	e3:SetOperation(c16165939.spop)
	c:RegisterEffect(e3)
end
-- ①效果的触发怪兽过滤条件：表侧表示且不是效果怪兽的怪兽
function c16165939.cfilter(c)
	return c:IsFaceup() and not c:IsType(TYPE_EFFECT)
end
-- ①效果的发动条件：检查本次特殊召唤成功的怪兽组中是否存在至少1只符合条件的非效果怪兽
function c16165939.descon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c16165939.cfilter,1,nil)
end
-- ①效果的目标函数：检查对方场上是否有卡并选择对方场上1张卡作为破坏对象
function c16165939.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) end
	-- 检查对方场上是否存在至少1张可成为对象的卡
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向自己发送选择要破坏的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 选择对方场上1张卡作为效果对象
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置当前连锁的操作信息为破坏选中的卡片
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- ①效果的处理函数：若对象卡仍与效果有联系则将其破坏
function c16165939.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的对方场上那张对象卡
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 以效果原因破坏该对象卡
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
-- ②效果的发动条件：检查这张卡此前是否在自己控制的魔法与陷阱区域且被对方的效果破坏
function c16165939.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_SZONE) and c:IsPreviousControler(tp)
		and rp==1-tp and c:IsReason(REASON_EFFECT)
end
-- ②效果的特殊召唤怪兽过滤条件：不是效果怪兽且可被特殊召唤的怪兽
function c16165939.spfilter(c,e,tp)
	return not c:IsType(TYPE_EFFECT) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的目标函数：检查自己怪兽区有空位且手卡·卡组·墓地存在可特招的非效果怪兽
function c16165939.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己的怪兽区域是否还有空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己的手卡·卡组·墓地是否存在至少1只可被特殊召唤的非效果怪兽
		and Duel.IsExistingMatchingCard(c16165939.spfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置当前连锁的操作信息为从自己手卡·卡组·墓地特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)
end
-- ②效果的处理函数：从自己手卡·卡组·墓地选1只非效果怪兽表侧表示特殊召唤
function c16165939.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区域是否仍有空位，没有则结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择要特殊召唤的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 受王家长眠之谷效果限制，从自己手卡·卡组·墓地选择1只非效果怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c16165939.spfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

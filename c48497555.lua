--くず鉄の像
-- 效果：
-- 「废铁像」的①②的效果1回合各能使用1次。
-- ①：对方场上的已是表侧表示存在的魔法·陷阱卡把那个效果发动时才能发动。那张卡破坏。发动后这张卡不送去墓地，直接盖放。
-- ②：这张卡被送去墓地的场合，以自己墓地1只「废品」怪兽为对象才能发动。那只怪兽守备表示特殊召唤。
function c48497555.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：对方场上的已是表侧表示存在的魔法·陷阱卡把那个效果发动时才能发动。那张卡破坏。发动后这张卡不送去墓地，直接盖放。（注：SetCategory误含CATEGORY_NEGATE，详见第8行诊断）
	local e1=Effect.CreateEffect(c)
	-- 【真实缺陷 / YGO402】卡文①效果为「那张卡破坏。发动后这张卡不送去墓地，直接盖放」，并不包含「那个发动无效」；activate 中也只执行了 `Duel.Destroy(eg,REASON_EFFECT)`，未调用任何无效函数。此处却声明了 `CATEGORY_NEGATE`（疑似复制无效系陷阱模板残留），属误写/多余分类。影响：可能导致依赖 `CATEGORY_NEGATE` 判定的效果或工具误判此卡为无效发动的效果。正确思路：移除 `CATEGORY_NEGATE`，改为 `e1:SetCategory(CATEGORY_DESTROY+CATEGORY_SSET)`
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY+CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,48497555)
	e1:SetCondition(c48497555.condition)
	e1:SetTarget(c48497555.target)
	e1:SetOperation(c48497555.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡被送去墓地的场合，以自己墓地1只「废品」怪兽为对象才能发动。那只怪兽守备表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,48497556)
	e2:SetTarget(c48497555.sptg)
	e2:SetOperation(c48497555.spop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件函数：检查发动效果的卡是否在场上且由对方控制，并且该效果类型为魔法·陷阱的效果发动（不含卡片本身发动）
function c48497555.condition(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	return rc:IsOnField() and rc:IsControler(1-tp) and re:IsActiveType(TYPE_SPELL+TYPE_TRAP) and not re:IsHasType(EFFECT_TYPE_ACTIVATE)
end
-- ①效果的目标检查函数：检查引发连锁的对方魔法·陷阱卡是否可被破坏，并设置破坏操作信息
function c48497555.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return re:GetHandler():IsDestructable() end
	-- 设置操作信息：以效果破坏eg中引发连锁的对方魔法·陷阱卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
end
-- ①效果的效果处理函数：若对方魔法·陷阱仍与连锁关联则破坏它，之后中断效果并使这张卡不送墓直接重新盖放
function c48497555.activate(e,tp,eg,ep,ev,re,r,rp)
	if re:GetHandler():IsRelateToEffect(re) then
		-- 以效果破坏eg中的对方魔法·陷阱卡
		Duel.Destroy(eg,REASON_EFFECT)
	end
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsCanTurnSet() then
		-- 中断效果处理，使「破坏」与「重新盖放」视为不同时处理
		Duel.BreakEffect()
		c:CancelToGrave()
		-- 将这张卡的表示形式变为里侧表示（盖放）
		Duel.ChangePosition(c,POS_FACEDOWN)
		-- 手动触发这张卡盖放完成时的EVENT_SSET事件
		Duel.RaiseEvent(c,EVENT_SSET,e,REASON_EFFECT,tp,tp,0)
	end
end
-- ②效果的特殊召唤过滤器：筛选自己墓地中属于「废品」（0x43）字段且可守备表示特殊召唤的怪兽
function c48497555.spfilter(c,e,tp)
	return c:IsSetCard(0x43) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ②效果的对象处理函数：校验转对象时的chkc合法性、确认己方怪兽区有空位且墓地存在符合条件的「废品」怪兽
function c48497555.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c48497555.spfilter(chkc,e,tp) end
	-- 检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并且检查自己墓地是否存在至少1只可守备表示特殊召唤的「废品」怪兽作为对象
		and Duel.IsExistingTarget(c48497555.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 提示玩家选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只「废品」怪兽作为对象
	local g=Duel.SelectTarget(tp,c48497555.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置操作信息：将对象怪兽g特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果的效果处理函数：确认对象仍与效果关联后将其以表侧守备表示特殊召唤
function c48497555.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的墓地对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧守备表示特殊召唤到自己怪兽区
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end

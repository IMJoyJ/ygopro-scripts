--魔鍵召獣－アンシャラボラス
-- 效果：
-- 「魔键」怪兽＋衍生物以外的通常怪兽
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡融合召唤成功的场合才能发动。从自己墓地选1张「魔键-马夫提亚」加入手卡。
-- ②：1回合1次，以持有和自己墓地的通常怪兽或者「魔键」怪兽的其中任意种相同属性的1只对方的攻击表示怪兽为对象才能发动。那只怪兽变成守备表示，那个守备力下降1000。
-- ③：这张卡战斗破坏的怪兽不去墓地而除外。
function c45655875.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置融合召唤手续：「魔键」怪兽(0x165)＋衍生物以外的通常怪兽各1只，允许替代融合素材
	aux.AddFusionProcFun2(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0x165),c45655875.ffilter,true)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡融合召唤成功的场合才能发动。从自己墓地选1张「魔键-马夫提亚」加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(45655875,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,45655875)
	e1:SetCondition(c45655875.thcon)
	e1:SetTarget(c45655875.thtg)
	e1:SetOperation(c45655875.thop)
	c:RegisterEffect(e1)
	-- ②：1回合1次，以持有和自己墓地的通常怪兽或者「魔键」怪兽的其中任意种相同属性的1只对方的攻击表示怪兽为对象才能发动。那只怪兽变成守备表示，那个守备力下降1000。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(45655875,1))
	e2:SetCategory(CATEGORY_POSITION)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1)
	e2:SetTarget(c45655875.sptg)
	e2:SetOperation(c45655875.spop)
	c:RegisterEffect(e2)
	-- ③：这张卡战斗破坏的怪兽不去墓地而除外。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_BATTLE_DESTROY_REDIRECT)
	-- 【缺陷/YGO302】单卡永续效果缺少 EFFECT_FLAG_SINGLE_RANGE 标志：e3 设置了 EFFECT_TYPE_SINGLE 和 SetRange(LOCATION_MZONE)，但未设置 e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)。核查 ocgcore effect.cpp 可知，引擎仅在存在 EFFECT_FLAG_SINGLE_RANGE 时才会检查 in_range(phandler)、STATUS_EFFECT_ENABLED 及 POS_FACEUP，因此当前 SetRange(LOCATION_MZONE) 完全不生效。实际影响：范围限制与表侧表示/效果启用校验被绕过。正确做法应补充 e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)。
	e3:SetRange(LOCATION_MZONE)
	e3:SetValue(LOCATION_REMOVED)
	c:RegisterEffect(e3)
end
-- 定义第2个融合素材的过滤函数：作为融合素材时为通常怪兽且不是衍生物
function c45655875.ffilter(c)
	return c:IsFusionType(TYPE_NORMAL) and not c:IsType(TYPE_TOKEN)
end
-- 定义①效果的发动条件函数：仅在这张卡以融合召唤方式特殊召唤成功时满足
function c45655875.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
-- 定义①效果的回收过滤函数：卡号为「魔键-马夫提亚」(99426088)且可以加入手卡
function c45655875.thfilter(c)
	return c:IsCode(99426088) and c:IsAbleToHand()
end
-- 定义①效果的发动检查与操作信息函数：检查墓地存在可回收的「魔键-马夫提亚」并登记加入手卡的操作信息
function c45655875.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动合法性（chk==0）：确认自己墓地至少存在1张满足 thfilter 的「魔键-马夫提亚」
	if chk==0 then return Duel.IsExistingMatchingCard(c45655875.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 设置从自己墓地将1张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
-- 定义①效果的处理函数：从自己墓地选择1张「魔键-马夫提亚」加入手卡
function c45655875.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方发送选择提示：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己墓地选择1张满足 thfilter 且不受王家长眠之谷影响的「魔键-马夫提亚」
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c45655875.thfilter),tp,LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的「魔键-马夫提亚」加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end
-- 定义②效果的墓地参照过滤函数：与指定属性相同，且为通常怪兽或「魔键」(0x165)怪兽
function c45655875.gfilter(c,att)
	return c:IsAttribute(att) and (c:IsType(TYPE_NORMAL) or c:IsSetCard(0x165))
end
-- 定义②效果的对象过滤函数：表侧攻击表示、可改变表示形式，且自己墓地存在与其属性相同的通常怪兽或「魔键」怪兽
function c45655875.filter(c,tp)
	return c:IsPosition(POS_FACEUP_ATTACK) and c:IsCanChangePosition()
		-- 检查自己墓地是否存在至少1只与目标怪兽属性相同的通常怪兽或「魔键」怪兽
		and Duel.IsExistingMatchingCard(c45655875.gfilter,tp,LOCATION_GRAVE,0,1,nil,c:GetAttribute())
end
-- 定义②效果的发动检查与取对象函数：同时处理转对象校验（已限定对方LOCATION_MZONE）及发动前合法性检查
function c45655875.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and c45655875.filter(chkc,tp) end
	-- 检查发动合法性（chk==0）：确认对方怪兽区至少存在1只满足 filter 且可成为对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(c45655875.filter,tp,0,LOCATION_MZONE,1,nil,tp) end
	-- 向己方发送选择提示：请选择表侧攻击表示的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUPATTACK)  --"请选择表侧攻击表示的怪兽"
	-- 从对方怪兽区选择1只满足 filter 的表侧攻击表示怪兽作为对象
	local g=Duel.SelectTarget(tp,c45655875.filter,tp,0,LOCATION_MZONE,1,1,nil,tp)
	-- 设置改变对象怪兽表示形式的操作信息
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,1,0,0)
end
-- 定义②效果的处理函数：将仍为表侧攻击表示的对象怪兽变为表侧守备表示，并令其守备力永久下降1000
function c45655875.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取②效果的唯一对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 确认对象仍与效果有联系、处于表侧攻击表示，且成功将其变更为表侧守备表示
	if tc:IsRelateToEffect(e) and tc:IsPosition(POS_FACEUP_ATTACK) and Duel.ChangePosition(tc,POS_FACEUP_DEFENSE)~=0 then
		-- 那只怪兽变成守备表示，那个守备力下降1000。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_DEFENSE)
		e1:SetValue(-1000)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end

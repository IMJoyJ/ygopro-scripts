--霊神統一
-- 效果：
-- ①：只要这张卡在魔法与陷阱区域存在，自己场上的「灵神的圣殿」不会被效果破坏，不会成为对方的效果的对象。
-- ②：1回合1次，把自己场上1只怪兽解放才能发动。原本属性和解放的怪兽不同的1只「元素灵剑士」怪兽从卡组特殊召唤。
-- ③：把魔法与陷阱区域的表侧表示的这张卡送去墓地才能发动。手卡全部丢弃。那之后，从自己墓地选这个效果丢弃的卡数量的「灵神」怪兽加入手卡。
function c11167052.initial_effect(c)
	-- 记录这张卡的文本记述了「灵神的圣殿」(61557074)
	aux.AddCodeList(c,61557074)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	c:RegisterEffect(e1)
	-- ①：只要这张卡在魔法与陷阱区域存在，自己场上的「灵神的圣殿」不会成为对方的效果的对象。（注：e3克隆本效果赋予不会因效果破坏的抗性）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	-- 设置效果代码为不能成为效果的对象（【诊断核查/YGO317】未设置EFFECT_FLAG_IGNORE_IMMUNE；虽然本卡intg仅限定为场地魔法「灵神的圣殿」而非怪兽，常规不会触发全抗怪兽场景，但若「灵神的圣殿」因其他效果获得免疫效果影响的状态，缺少EFFECT_FLAG_IGNORE_IMMUNE会导致ocgcore中filter_effect判定使其无法正常适用取对象抗性，建议补充该标志以求严谨）
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_ONFIELD,0)
	e2:SetTarget(c11167052.intg)
	-- 使用aux.tgoval限定为仅不能成为对方效果的对象
	e2:SetValue(aux.tgoval)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	-- ②：1回合1次，把自己场上1只怪兽解放才能发动。原本属性和解放的怪兽不同的1只「元素灵剑士」怪兽从卡组特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(11167052,0))  --"特殊召唤"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetCountLimit(1)
	e4:SetHintTiming(0,TIMING_END_PHASE)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCost(c11167052.spcost)
	e4:SetTarget(c11167052.sptg)
	e4:SetOperation(c11167052.spop)
	c:RegisterEffect(e4)
	-- ③：把魔法与陷阱区域的表侧表示的这张卡送去墓地才能发动。手卡全部丢弃。那之后，从自己墓地选这个效果丢弃的卡数量的「灵神」怪兽加入手卡。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(11167052,1))  --"墓地回收"
	e5:SetCategory(CATEGORY_HANDES_SELF+CATEGORY_TOHAND)
	e5:SetType(EFFECT_TYPE_QUICK_O)
	e5:SetCode(EVENT_FREE_CHAIN)
	e5:SetHintTiming(0,TIMING_END_PHASE)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCondition(c11167052.thcon)
	e5:SetCost(c11167052.thcost)
	e5:SetTarget(c11167052.thtg)
	e5:SetOperation(c11167052.thop)
	c:RegisterEffect(e5)
end
-- 定义受保护对象过滤条件：表侧表示的「灵神的圣殿」(61557074)
function c11167052.intg(e,c)
	return c:IsFaceup() and c:IsCode(61557074)
end
-- ②效果的cost标记函数：将label设为100以便在sptg中执行选解放对象并支付cost的标准流程
function c11167052.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(100)
	if chk==0 then return true end
end
-- 定义可解放的怪兽过滤条件
function c11167052.filter1(c,e,tp)
	-- 检查卡组是否存在原本属性与该怪兽不同的「元素灵剑士」怪兽且可特殊召唤
	return Duel.IsExistingMatchingCard(c11167052.filter2,tp,LOCATION_DECK,0,1,nil,e,tp,c:GetOriginalAttribute())
		-- 检查解放该怪兽后自己怪兽区域是否有足够空位
		and Duel.GetMZoneCount(tp,c)>0
end
-- 定义可从卡组特殊召唤的「元素灵剑士」怪兽过滤条件（原本属性与解放的怪兽不同）
function c11167052.filter2(c,e,tp,att)
	return c:IsSetCard(0x400d) and c:GetOriginalAttribute()~=att and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的target函数：检查条件、选择并解放1只怪兽作为cost，记录其原本属性并声明特召操作信息
function c11167052.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		if e:GetLabel()~=100 then return false end
		e:SetLabel(0)
		-- 发动时检查label标记及自己场上是否存在至少1只满足filter1的可解放怪兽
		return Duel.CheckReleaseGroup(tp,c11167052.filter1,1,nil,e,tp)
	end
	-- 让玩家选择1只满足filter1的怪兽准备解放
	local rg=Duel.SelectReleaseGroup(tp,c11167052.filter1,1,1,nil,e,tp)
	e:SetLabel(rg:GetFirst():GetOriginalAttribute())
	-- 解放所选怪兽作为发动代价（REASON_COST）
	Duel.Release(rg,REASON_COST)
	-- 设置连锁操作信息：预计从自己卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ②效果处理函数：检查格子后从卡组选择原本属性不同的「元素灵剑士」怪兽特殊召唤
function c11167052.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区域是否还有可用空位，没有则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local att=e:GetLabel()
	-- 向发动玩家提示“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从卡组选择1只满足filter2条件的「元素灵剑士」怪兽
	local g=Duel.SelectMatchingCard(tp,c11167052.filter2,tp,LOCATION_DECK,0,1,1,nil,e,tp,att)
	if g:GetCount()>0 then
		-- 将选出的「元素灵剑士」怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ③效果的发动条件：自身必须处于表侧表示且已生效状态（STATUS_EFFECT_ENABLED）
function c11167052.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsStatus(STATUS_EFFECT_ENABLED)
end
-- ③效果的cost函数：检查并将魔法与陷阱区域表侧表示的这张卡送去墓地
function c11167052.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将自身作为发动代价送去墓地（REASON_COST）
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 定义可回收的「灵神」怪兽过滤条件
function c11167052.thfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x113) and c:IsAbleToHand()
end
-- ③效果的target函数：检查手卡数量大于0且墓地存在至少同等数量的可回收「灵神」怪兽，并设置操作信息
function c11167052.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取发动玩家当前的手卡卡片组
	local hg=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
	local ct=hg:GetCount()
	-- 发动时检查至少有1张手卡，且自己墓地存在至少与手卡数量相等的「灵神」怪兽
	if chk==0 then return ct>0 and Duel.IsExistingMatchingCard(c11167052.thfilter,tp,LOCATION_GRAVE,0,ct,nil) end
	-- 设置连锁操作信息：预计丢弃自己当前全部手卡
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,hg,ct,0,0)
	-- 设置连锁操作信息：预计从自己墓地将手卡数量的卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,ct,tp,LOCATION_GRAVE)
end
-- ③效果处理函数：丢弃全部手卡，再从墓地选择实际丢弃数量的「灵神」怪兽加入手卡
function c11167052.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时重新获取发动玩家当前的手卡卡片组
	local hg=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
	-- 以效果丢弃方式将手卡全部送去墓地，并记录实际丢弃数量ct
	local ct=Duel.SendtoGrave(hg,REASON_EFFECT+REASON_DISCARD)
	if ct<=0 then return end
	-- 向发动玩家提示“请选择要加入手牌的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己墓地恰好选择ct张满足thfilter条件的「灵神」怪兽
	local g=Duel.SelectMatchingCard(tp,c11167052.thfilter,tp,LOCATION_GRAVE,0,ct,ct,nil)
	if g:GetCount()>0 then
		-- 中断当前效果，使“丢弃手卡”与“加入手卡”视为不同时处理（对应卡文“那之后”，会造成错时点）
		Duel.BreakEffect()
		-- 将选出的「灵神」怪兽加入发动玩家手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end

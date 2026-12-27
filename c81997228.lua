--プランキッズ・ハウスバトラー
-- 效果：
-- 「调皮宝贝·火灯娃」＋「调皮宝贝·水滴娃」＋「调皮宝贝·脉冲娃」
-- 这张卡不用融合召唤不能特殊召唤。这个卡名的②的效果1回合只能使用1次。
-- ①：把这张卡解放才能发动。对方场上的怪兽全部破坏。这个效果在对方回合也能发动。
-- ②：这张卡被对方送去墓地的场合，以融合怪兽以外的自己墓地1只怪兽为对象才能发动。那只怪兽特殊召唤。
function c81997228.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置融合素材为「调皮宝贝·火灯娃」＋「调皮宝贝·水滴娃」＋「调皮宝贝·脉冲娃」，允许使用融合代用怪兽及融合召唤
	aux.AddFusionProcCode3(c,81119816,18236002,55725117,true,true)
	-- 这张卡不用融合召唤不能特殊召唤。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 限定特殊召唤方式必须为融合召唤
	e0:SetValue(aux.fuslimit)
	c:RegisterEffect(e0)
	-- ①：把这张卡解放才能发动。对方场上的怪兽全部破坏。这个效果在对方回合也能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(81997228,0))
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c81997228.descost)
	e1:SetTarget(c81997228.destg)
	e1:SetOperation(c81997228.desop)
	c:RegisterEffect(e1)
	-- ②：这张卡被对方送去墓地的场合，以融合怪兽以外的自己墓地1只怪兽为对象才能发动。那只怪兽特殊召唤。（这个卡名的②的效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(81997228,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,81997228)
	e2:SetCondition(c81997228.spcon)
	e2:SetTarget(c81997228.sptg)
	e2:SetOperation(c81997228.spop)
	c:RegisterEffect(e2)
end
-- 筛选自己场上表侧表示或墓地中带有替代解放效果（25725326）且可作为代价除外的卡
function c81997228.excostfilter(c,tp)
	return (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE)) and c:IsAbleToRemoveAsCost() and c:IsHasEffect(25725326,tp)
end
-- 支付①效果代价：收集可替代解放除外的卡（25725326）及自身（若可解放），选择1张并将其除外或解放
function c81997228.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己场上及墓地中符合替代解放条件的卡片组
	local g=Duel.GetMatchingGroup(c81997228.excostfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,nil,tp)
	if e:GetHandler():IsReleasable() then g:AddCard(e:GetHandler()) end
	if chk==0 then return #g>0 end
	local tc
	if #g>1 then
		-- 向自己发送选择提示：请选择要解放或代替解放除外的卡
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(25725326,0))  --"请选择要解放或代替解放除外的卡"
		tc=g:Select(tp,1,1,nil):GetFirst()
	else
		tc=g:GetFirst()
	end
	local te=tc:IsHasEffect(25725326,tp)
	if te then
		te:UseCountLimit(tp)
		-- 若选择了带有25725326效果的卡，则将其表侧除外以代替解放作为代价
		Duel.Remove(tc,POS_FACEUP,REASON_COST+REASON_REPLACE)
	else
		-- 否则将自身解放作为代价
		Duel.Release(tc,REASON_COST)
	end
end
-- ①效果的对象/适用检查与信息设置：确认对方怪兽区至少有1只怪兽，并设置破坏操作信息
function c81997228.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取对方场上所有怪兽组成的卡片组
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
	if chk==0 then return #g>0 end
	-- 设置破坏操作信息，预计破坏对方场上的全部怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end
-- ①效果处理：将对方场上的怪兽全部以效果破坏
function c81997228.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取处理时对方场上所有怪兽组成的卡片组
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
	-- 将对方场上的全部怪兽以效果破坏
	Duel.Destroy(g,REASON_EFFECT)
end
-- ②效果发动条件：这张卡原本由自己控制且是被对方（效果或战斗等）送去墓地
function c81997228.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return rp==1-tp and c:IsPreviousControler(tp)
end
-- 筛选非融合怪兽且可以特殊召唤到自己场上的怪兽
function c81997228.spfilter(c,e,tp)
	return not c:IsType(TYPE_FUSION) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果对象检查与选择：验证转对象合法性、确认自己怪兽区有空位且墓地存在满足条件的怪兽，选择1只作为对象
function c81997228.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【缺陷/防御性修正 YGO304】if chkc 分支缺少 chkc:IsControler(tp) 单侧控制者限定，与同函数 Duel.IsExistingTarget/SelectTarget 仅限自己墓地(tp,LOCATION_GRAVE,0)不一致；当前 OCG 暂无非场上转对象卡故暂未引发实战错误，但规范写法应为 if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c81997228.spfilter(chkc,e,tp) end
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c81997228.spfilter(chkc,e,tp) end
	-- 检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只可成为对象的非融合怪兽
		and Duel.IsExistingTarget(c81997228.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向自己发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只符合条件的非融合怪兽作为对象
	local g=Duel.SelectTarget(tp,c81997228.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置特殊召唤操作信息，对象为选中的1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果处理：若对象仍与效果有关联，则将其表侧表示特殊召唤到自己场上
function c81997228.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选中的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end

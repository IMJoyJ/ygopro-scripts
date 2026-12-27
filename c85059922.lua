--超魔導戦士－マスター・オブ・カオス
-- 效果：
-- 「黑魔术师」＋「混沌」仪式怪兽
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：这张卡融合召唤的场合，以自己墓地1只光·暗属性怪兽为对象才能发动。那只怪兽特殊召唤。
-- ②：把自己场上的光·暗属性怪兽各1只解放才能发动。对方场上的怪兽全部除外。
-- ③：融合召唤的这张卡被战斗·效果破坏的场合，以自己墓地1张魔法卡为对象才能发动。那张卡加入手卡。
function c85059922.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加融合召唤手续：指定「黑魔术师」（46986414）和1只满足matfilter条件的怪兽为融合素材，允许使用融合素材替代怪兽及在额外卡组正规融合召唤。
	aux.AddFusionProcCodeFun(c,46986414,c85059922.matfilter,1,true,true)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡融合召唤的场合，以自己墓地1只光·暗属性怪兽为对象才能发动。那只怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(85059922,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,85059922)
	e1:SetCondition(c85059922.spcon)
	e1:SetTarget(c85059922.sptg)
	e1:SetOperation(c85059922.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：把自己场上的光·暗属性怪兽各1只解放才能发动。对方场上的怪兽全部除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(85059922,1))
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,85059923)
	e2:SetCost(c85059922.remcost)
	e2:SetTarget(c85059922.remtg)
	e2:SetOperation(c85059922.remop)
	c:RegisterEffect(e2)
	-- 这个卡名的③的效果1回合只能使用1次。③：融合召唤的这张卡被战斗·效果破坏的场合，以自己墓地1张魔法卡为对象才能发动。那张卡加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(85059922,2))
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCountLimit(1,85059924)
	e3:SetCondition(c85059922.thcon)
	e3:SetTarget(c85059922.thtg)
	e3:SetOperation(c85059922.thop)
	c:RegisterEffect(e3)
end
-- 融合素材过滤函数：筛选「混沌」字段的仪式怪兽（详见下一行YGO318缺陷说明）。
function c85059922.matfilter(c)
	-- 判定卡片是否为「混沌」（0xcf）字段的仪式怪兽。【脚本缺陷/YGO318】此处作为融合召唤手续素材过滤函数，却使用了通用谓词IsSetCard与IsType而非融合素材专用接口；若怪兽受到追加融合素材字段/种类等效果影响将无法正确判定。应改用c:IsFusionSetCard(0xcf) and c:IsFusionType(TYPE_MONSTER) and c:IsFusionType(TYPE_RITUAL)（或合并为IsFusionType(TYPE_MONSTER+TYPE_RITUAL)）。
	return c:IsSetCard(0xcf) and c:IsType(TYPE_MONSTER) and c:IsType(TYPE_RITUAL)
end
-- ①效果发动条件：检查这张卡是否是以融合召唤方式特殊召唤的。
function c85059922.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
-- ①效果苏生过滤函数：筛选暗或光属性且可被特殊召唤的怪兽。
function c85059922.spfilter(c,e,tp)
	return c:IsAttribute(ATTRIBUTE_DARK+ATTRIBUTE_LIGHT) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果对象与发动判定：检查自己怪兽区有空位且墓地存在至少1只可特殊召唤的光·暗属性怪兽。
function c85059922.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c85059922.spfilter(chkc,e,tp) end
	-- 发动前检查（chk==0）：确认自己主要怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动前检查（chk==0）：确认自己墓地存在至少1只符合spfilter条件且可成为对象的光·暗属性怪兽。
		and Duel.IsExistingTarget(c85059922.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向自己玩家显示“请选择要特殊召唤的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只符合spfilter条件的光·暗属性怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c85059922.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置连锁操作信息：预计从墓地特殊召唤所选的1只对象怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果处理：获取效果对象，若仍与效果关联则将其特殊召唤到自己场上。
function c85059922.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果指定的第1个对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果解放代价过滤函数：筛选自己场上（或受暗影敌托邦等影响可解放的对方表侧）光·暗属性怪兽，且确保解放它后对方场上仍至少有1只可除外的怪兽。
function c85059922.remcostfilter(c,tp)
	return c:IsAttribute(ATTRIBUTE_DARK+ATTRIBUTE_LIGHT) and (c:IsControler(tp) or c:IsFaceup())
		-- 检查在排除当前待解放怪兽c后，对方怪兽区是否仍存在至少1只可被除外的怪兽。
		and Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_MZONE,1,c)
end
-- ②效果发动代价：从可解放的怪兽中选出光·暗属性各1只（共2只），处理额外解放次数后解放。
function c85059922.remcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己可解放的卡片组，并用remcostfilter筛选出符合光·暗属性等条件的候选怪兽。
	local g=Duel.GetReleaseGroup(tp):Filter(c85059922.remcostfilter,nil,tp)
	-- 发动前检查（chk==0）：确认候选怪兽组中能否选出正好2只、分别为光属性和暗属性的组合。
	if chk==0 then return g:CheckSubGroup(aux.gfcheck,2,2,Card.IsAttribute,ATTRIBUTE_LIGHT,ATTRIBUTE_DARK) end
	-- 向自己玩家显示“请选择要解放的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	-- 让玩家从候选怪兽组中选出光属性与暗属性各1只（共2只）作为解放代价。
	local sg=g:SelectSubGroup(tp,aux.gfcheck,false,2,2,Card.IsAttribute,ATTRIBUTE_LIGHT,ATTRIBUTE_DARK)
	-- 结算类似「暗影敌托邦」等代替解放对方怪兽效果的使用次数限制。
	aux.UseExtraReleaseCount(sg,tp)
	-- 将选中的2只光·暗属性怪兽作为效果发动代价解放。
	Duel.Release(sg,REASON_COST)
end
-- ②效果目标判定：检查对方怪兽区存在可除外的怪兽，并设置全部除外的操作信息。
function c85059922.remtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认对方怪兽区存在至少1只可被除外的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_MZONE,1,nil) end
	-- 获取对方怪兽区当前所有可被除外的怪兽。
	local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_MZONE,nil)
	-- 设置连锁操作信息：预计将获取到的对方场上全部可除外怪兽除外。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,g:GetCount(),0,0)
end
-- ②效果处理：获取对方怪兽区所有可被除外的怪兽并全部表侧除外。
function c85059922.remop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取处理时对方怪兽区所有可被除外的怪兽。
	local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_MZONE,nil)
	-- 将对方怪兽区这些怪兽全部以表侧表示因效果除外。
	Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
end
-- ③效果发动条件：检查这张卡此前在怪兽区、是以融合召唤方式登场的，且被战斗或效果破坏。
function c85059922.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsSummonType(SUMMON_TYPE_FUSION) and bit.band(r,REASON_EFFECT+REASON_BATTLE)~=0
end
-- ③效果回收过滤函数：筛选可以加入手卡的魔法卡。
function c85059922.thfilter(c)
	return c:IsType(TYPE_SPELL) and c:IsAbleToHand()
end
-- ③效果对象与发动判定：检查自己墓地存在可加入手卡的魔法卡并选1张为对象。
function c85059922.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c85059922.thfilter(chkc) end
	-- 发动前检查（chk==0）：确认自己墓地存在至少1张符合thfilter条件且可成为对象的魔法卡。
	if chk==0 then return Duel.IsExistingTarget(c85059922.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己玩家显示“请选择要加入手牌的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己墓地选择1张符合thfilter条件的魔法卡作为效果对象。
	local g=Duel.SelectTarget(tp,c85059922.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置连锁操作信息：预计将所选的1张对象魔法卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ③效果处理：获取效果对象，若仍与效果关联则将其加入手卡。
function c85059922.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果指定的第1个对象魔法卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象魔法卡因效果加入持有者手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end

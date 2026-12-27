--アマゾネスの斥候
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：把这张卡以外的手卡1只「亚马逊」怪兽给对方观看才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡被战斗破坏送去墓地时，以「亚马逊斥候」以外的自己墓地1只「亚马逊」怪兽为对象才能发动。那只怪兽加入手卡或回到卡组。
function c31102447.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：把这张卡以外的手卡1只「亚马逊」怪兽给对方观看才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(31102447,0))  --"这张卡从手卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,31102447)
	e1:SetCost(c31102447.spcost)
	e1:SetTarget(c31102447.sptg)
	e1:SetOperation(c31102447.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡被战斗破坏送去墓地时，以「亚马逊斥候」以外的自己墓地1只「亚马逊」怪兽为对象才能发动。那只怪兽加入手卡或回到卡组。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(31102447,1))  --"怪兽回到手卡或者卡组"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_BATTLE_DESTROYED)
	e2:SetCondition(c31102447.thcon)
	e2:SetTarget(c31102447.thtg)
	e2:SetOperation(c31102447.thop)
	c:RegisterEffect(e2)
end
-- 定义①效果代价筛选函数：筛选卡名含有「亚马逊」(0x4)、属于怪兽且当前未公开的手卡。
function c31102447.cfilter(c)
	return c:IsSetCard(0x4) and c:IsType(TYPE_MONSTER) and not c:IsPublic()
end
-- 定义①效果的发动代价函数：向对方展示手卡中除自身外1只未公开的「亚马逊」怪兽。
function c31102447.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中是否存在除本卡外至少1只满足条件的「亚马逊」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c31102447.cfilter,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 向发动玩家发送选择给对方确认的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 让发动玩家从自己手卡中选择1只除本卡外满足条件的「亚马逊」怪兽。
	local g=Duel.SelectMatchingCard(tp,c31102447.cfilter,tp,LOCATION_HAND,0,1,1,e:GetHandler())
	-- 将所选怪兽给对方确认观看。
	Duel.ConfirmCards(1-tp,g)
	-- 洗切发动玩家的手卡以重置手卡公开状态检测。
	Duel.ShuffleHand(tp)
end
-- 定义①效果的目标检查与操作信息设置函数。
function c31102447.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有可用的空格以供特殊召唤。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记效果操作信息：预计特殊召唤本卡1张。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义①效果的结算处理函数：将本卡从手卡表侧表示特殊召唤。
function c31102447.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 在有联系的前提下将本卡以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义②效果的发动条件函数：检查这张卡被战斗破坏后是否位于墓地。
function c31102447.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLocation(LOCATION_GRAVE)
end
-- 定义②效果的对象筛选函数：筛选卡名含有「亚马逊」(0x4)、卡号不为「亚马逊斥候」(31102447)、且可以加入手卡或回到卡组的怪兽。
function c31102447.thfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x4) and not c:IsCode(31102447) and (c:IsAbleToHand() or c:IsAbleToDeck())
end
-- 定义②效果的对象校验与目标设置函数。
function c31102447.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【规范提示/YGO304】对象转移校验分支：检查转移目标是否在墓地且满足thfilter，但与第57/59行单侧限定自己墓地(tp,LOCATION_GRAVE,0)不一致，缺少chkc:IsControler(tp)检查。当前OCG暂无能转移墓地对象的卡，实际暂不触发异常，属防御性修正建议。
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c31102447.thfilter(chkc) end
	-- 检查自己墓地是否存在至少1只满足条件的可取对象「亚马逊」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c31102447.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向发动玩家发送选择要返回手卡的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让发动玩家从自己墓地选择1只满足条件的怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c31102447.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	if not g:GetFirst():IsAbleToHand() then
		-- 若对象卡不能加入手卡，则登记效果操作信息为将该卡返回卡组。
		Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
	elseif not g:GetFirst():IsAbleToDeck() then
		-- 否则若对象卡不能返回卡组，则登记效果操作信息为将该卡加入手卡。
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	end
end
-- 定义②效果的结算处理函数：将对象怪兽加入手卡或洗回卡组。
function c31102447.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的墓地「亚马逊」怪兽对象。
	local tc=Duel.GetFirstTarget()
	-- 判断对象是否仍与效果有联系且可以加入手卡，若不能回卡组或玩家选择加入手卡则走回手分支；注意若tc:IsRelateToEffect(e)为false时会直接落入else分支调用SendtoDeck，严格写法应先在外层检查关联。
	if tc:IsRelateToEffect(e) and tc:IsAbleToHand() and (not tc:IsAbleToDeck() or Duel.SelectYesNo(tp,aux.Stringid(31102447,2))) then  --"是否回到手卡？"
		-- 将对象怪兽以效果加入其持有者的手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		-- 向对方玩家确认加入手卡的怪兽。
		Duel.ConfirmCards(1-tp,tc)
	else
		-- 否则将该对象怪兽以效果洗回持有者的卡组。
		Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end

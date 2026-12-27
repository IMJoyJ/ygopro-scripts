--闇黒の魔王ディアボロス
-- 效果：
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：这张卡在手卡·墓地存在，自己场上的暗属性怪兽被解放的场合才能发动。这张卡特殊召唤。
-- ②：只要这张卡在怪兽区域存在，对方不能把这张卡解放，也不能作为效果的对象。
-- ③：把自己场上1只暗属性怪兽解放才能发动。对方选自身1张手卡回到卡组最上面或最下面。
function c50383626.initial_effect(c)
	-- ②：只要这张卡在怪兽区域存在，对方不能把这张卡解放。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_RELEASE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(0,1)
	e1:SetTarget(c50383626.rellimit)
	c:RegisterEffect(e1)
	-- ②：只要这张卡在怪兽区域存在，也不能作为对方的效果的对象。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	-- 设置不会成为效果对象的过滤函数aux.tgoval，仅允许自己（控制者）的效果取此卡为对象。
	e3:SetValue(aux.tgoval)
	c:RegisterEffect(e3)
	-- ①：这张卡在手卡·墓地存在，自己场上的暗属性怪兽被解放的场合才能发动。这张卡特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(50383626,0))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_RELEASE)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e4:SetCountLimit(1,50383626)
	e4:SetCondition(c50383626.spcon)
	e4:SetTarget(c50383626.sptg)
	e4:SetOperation(c50383626.spop)
	c:RegisterEffect(e4)
	-- ③：把自己场上1只暗属性怪兽解放才能发动。对方选自身1张手卡回到卡组最上面或最下面。（缺陷：tdop第75行HINT_SELECTMSG误发给tp而非1-tp）
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(50383626,1))
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1,50383627)
	e5:SetCost(c50383626.tdcost)
	e5:SetTarget(c50383626.tdtg)
	e5:SetOperation(c50383626.tdop)
	c:RegisterEffect(e5)
end
-- 解放限制目标函数：仅禁止对方解放本卡自身。
function c50383626.rellimit(e,c,tp)
	return c==e:GetHandler()
end
-- 触发过滤函数：检查被解放的卡原位置在场上、原控制者为自己且原场上属性包含暗属性。
function c50383626.spcfilter(c,tp)
	return c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousControler(tp) and bit.band(c:GetPreviousAttributeOnField(),ATTRIBUTE_DARK)~=0
end
-- ①效果发动条件函数：确认自身不在本次解放事件组eg中，且eg内存在满足spcfilter的卡。
function c50383626.spcon(e,tp,eg,ep,ev,re,r,rp)
	return not eg:IsContains(e:GetHandler()) and eg:IsExists(c50383626.spcfilter,1,nil,tp)
end
-- ①效果目标函数：确认自己怪兽区有空位且自身可被特殊召唤，并设置操作信息。
function c50383626.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己主要怪兽区是否存在空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记特殊召唤自身的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果处理函数：若自身仍与效果相关，则将其特殊召唤。
function c50383626.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将自身以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ③效果代价函数：检查并选择解放自己场上1只暗属性怪兽。
function c50383626.tdcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否有至少1只暗属性怪兽可被解放作为代价。
	if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsAttribute,1,nil,ATTRIBUTE_DARK) end
	-- 让自己选择场上1只暗属性怪兽作为解放对象。
	local g=Duel.SelectReleaseGroup(tp,Card.IsAttribute,1,1,nil,ATTRIBUTE_DARK)
	-- 以REASON_COST原因将选中的暗属性怪兽解放。
	Duel.Release(g,REASON_COST)
end
-- ③效果目标函数：确认对方手卡中至少有1张可返回卡组的卡。
function c50383626.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方手卡是否存在至少1张满足Card.IsAbleToDeck的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_HAND,1,nil) end
end
-- ③效果处理函数：让对方从自身手卡选1张并选择放回卡组最上面或最下面。（缺陷：第75行HINT_SELECTMSG目标玩家误写为tp而非1-tp）
function c50383626.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 【真缺陷/YGO126】此处将HINT_SELECTMSG提示发送给了tp而非实际进行选择的1-tp。经ocgcore(libduel.cpp:3763-3779)确认，该调用会写入last_select_hint[tp]并仅向tp客户端下发MSG_HINT；而第76行SelectMatchingCard由1-tp操作，导致提示发错客户端且1-tp看不到“请选择要返回卡组的卡”。应改为Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_TODECK)。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让对方从自己的手卡中选择1张可返回卡组的卡。
	local g=Duel.SelectMatchingCard(1-tp,Card.IsAbleToDeck,1-tp,LOCATION_HAND,0,1,1,nil)
	if g:GetCount()>0 then
		-- 让对方选择将所选手卡放回卡组最上面还是最下面。
		if Duel.SelectOption(1-tp,aux.Stringid(50383626,2),aux.Stringid(50383626,3))==0 then  --"卡组最上面/卡组最下面"
			-- 将对方所选的手卡以效果原因放回持有者卡组最顶端。
			Duel.SendtoDeck(g,nil,SEQ_DECKTOP,REASON_EFFECT)
		else
			-- 将对方所选的手卡以效果原因放回持有者卡组最底端。
			Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
		end
	end
end

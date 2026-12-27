--M∀LICE＜P＞March Hare
-- 效果：
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：这张卡在手卡存在的场合，自己·对方的主要阶段才能发动。从自己的手卡·墓地把这张卡以外的1张「码丽丝」卡除外，这张卡特殊召唤。
-- ②：对方不能把有这张卡位于所连接区的「码丽丝」连接怪兽作为效果的对象。
-- ③：这张卡被除外的场合，支付300基本分，以自己的除外状态的1只「码丽丝」怪兽为对象才能发动。那只怪兽加入手卡。
local s,id,o=GetID()
-- 注册卡片「码丽丝<兵卒>三月兔」的3个效果：①手卡二速除外特召，②对所连接「码丽丝」连接怪兽的取对象抗性，③被除外时支付300基本分回收除外区「码丽丝」怪兽。
function s.initial_effect(c)
	-- ①：这张卡在手卡存在的场合，自己·对方的主要阶段才能发动。从自己的手卡·墓地把这张卡以外的1张「码丽丝」卡除外，这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetHintTiming(0,TIMING_MAIN_END)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：对方不能把有这张卡位于所连接区的「码丽丝」连接怪兽作为效果的对象。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	-- 【真实脚本缺陷·YGO317】注册全场取对象抗性EFFECT_CANNOT_BE_EFFECT_TARGET。问题：e2缺少e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)。依据ocgcore(card.cpp:4060)实现，filter_effect默认检查目标是否免疫施加方效果，未设EFFECT_FLAG_IGNORE_IMMUNE时，处于全抗（不受其他卡效果影响）状态的「码丽丝」连接怪兽会免疫e2本身，导致对方反而可以将其选为效果对象（影响与取对象相关的发动/条件交互）。修复：补充e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)。
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	-- 设置取对象抗性的过滤值函数aux.tgoval，仅禁止对方玩家将目标作为效果对象。
	e2:SetValue(aux.tgoval)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetTarget(s.immtg)
	c:RegisterEffect(e2)
	-- ③：这张卡被除外的场合，支付300基本分，以自己的除外状态的1只「码丽丝」怪兽为对象才能发动。那只怪兽加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"加入手卡"
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_REMOVE)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1,id+o)
	e3:SetCost(s.thcost)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
end
-- 效果e1的发动条件：仅在主要阶段（自己或对方的主要阶段1/2）才能发动。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前是否处于主要阶段。
	return Duel.IsMainPhase()
end
-- 过滤函数：筛选可以被除外且属于「码丽丝」(0x1bf)字段的卡。
function s.cfilter(c)
	return c:IsAbleToRemove() and c:IsSetCard(0x1bf)
end
-- 效果e1的target函数：检查怪兽区空位、自身能否特召及手卡/墓地是否存在除自身外的可除外「码丽丝」卡。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动时自己主要怪兽区是否有至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己手卡或墓地中是否存在除这张卡以外的至少1张可除外的「码丽丝」卡。
		and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,e:GetHandler()) end
	-- 登记本次连锁将这张卡特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	-- 登记本次连锁从自己手卡·墓地除外1张卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
-- 效果e1的处理函数：从自己手卡·墓地选择1张满足条件的「码丽丝」卡除外，成功后特殊召唤自身。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向发动玩家tp发送提示（"请选择要除外的卡"）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让tp从自己手卡·墓地选择1张除自身外（若仍与效果保持联系）且不受王家长眠之谷影响的「码丽丝」卡。
	local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.cfilter),tp,LOCATION_GRAVE+LOCATION_HAND,0,1,1,aux.ExceptThisCard(e))
	-- 若成功选择了卡、将其表侧除外成功且此卡仍与效果保持联系，则继续处理特殊召唤。
	if sg:GetCount()>0 and Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)~=0 and c:IsRelateToEffect(e) then
		-- 将这张卡以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 效果e2的影响目标过滤：表侧表示、属于「码丽丝」字段的连接怪兽，且此卡位于其所连接区并且此卡尚未被战斗破坏确定。
function s.immtg(e,c)
	local lg=c:GetLinkedGroup()
	return c:IsFaceup() and c:IsType(TYPE_LINK) and c:IsSetCard(0x1bf)
		and lg and lg:IsContains(e:GetHandler()) and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
end
-- 效果e3的发动代价：检查并支付300点基本分。
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动玩家tp是否能够支付300点基本分。
	if chk==0 then return Duel.CheckLPCost(tp,300) end
	-- 让发动玩家tp支付300点基本分。
	Duel.PayLPCost(tp,300)
end
-- 过滤函数：筛选表侧表示（或除外区表侧）的「码丽丝」怪兽且可以加入手卡的卡。
function s.thfilter(c)
	return c:IsFaceupEx() and c:IsSetCard(0x1bf) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 效果e3的target函数：以自己除外状态的1只满足条件的「码丽丝」怪兽为对象并登记加入手卡操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) and s.thfilter(chkc) end
	-- 检查自己除外区是否存在至少1只满足thfilter的可取对象「码丽丝」怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.thfilter,tp,LOCATION_REMOVED,0,1,nil) end
	-- 向发动玩家tp发送提示（"请选择要加入手牌的卡"）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让tp从自己除外区选择1只满足thfilter的怪兽作为对象。
	local g=Duel.SelectTarget(tp,s.thfilter,tp,LOCATION_REMOVED,0,1,1,nil)
	-- 登记本次连锁将对象怪兽加入手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 效果e3的处理函数：若对象仍与效果保持联系，则加入手卡并给对方确认。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因将对象怪兽加入原持有者手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		-- 向对方玩家展示确认加入手卡的怪兽。
		Duel.ConfirmCards(1-tp,tc)
	end
end

--スプリガンズ・ブラザーズ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡从手卡·卡组送去墓地的场合，以「护宝炮妖兄弟」以外的自己墓地1只「护宝炮妖」怪兽为对象才能发动。那只怪兽守备表示特殊召唤。
-- ②：这张卡在手卡·场上·墓地存在的场合，以自己场上1只「护宝炮妖」超量怪兽为对象才能发动。把这张卡作为那只怪兽的超量素材。
function c67436768.initial_effect(c)
	-- ①：这张卡从手卡·卡组送去墓地的场合，以「护宝炮妖兄弟」以外的自己墓地1只「护宝炮妖」怪兽为对象才能发动。那只怪兽守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(67436768,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetCountLimit(1,67436768)
	e1:SetCondition(c67436768.spcon)
	e1:SetTarget(c67436768.sptg)
	e1:SetOperation(c67436768.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡在手卡·场上·墓地存在的场合，以自己场上1只「护宝炮妖」超量怪兽为对象才能发动。把这张卡作为那只怪兽的超量素材。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(67436768,1))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE)
	e2:SetCountLimit(1,67436769)
	e2:SetTarget(c67436768.ovtg)
	e2:SetOperation(c67436768.ovop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件：自身送去墓地前的位置必须是手卡或卡组
function c67436768.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_HAND+LOCATION_DECK)
end
-- ①效果的苏生过滤函数：「护宝炮妖」（0x155）字段、不是「护宝炮妖兄弟」（67436768），且能被守备表示特殊召唤
function c67436768.spfilter(c,e,tp)
	return c:IsSetCard(0x155) and not c:IsCode(67436768) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ①效果的目标函数：支持对象转移校验chkc，chk==0时检查自己怪兽区是否有空位且自己墓地存在符合spfilter条件的怪兽
function c67436768.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [防御性规范缺陷/YGO304] 对象转移校验if chkc缺少chkc:IsControler(tp)限定，与同函数只选自己墓地(tp,LOCATION_GRAVE,0)的Duel.IsExistingTarget不一致。当前OCG暂无非场上墓地转对象卡故实战暂不出错，但严谨起见应补上chkc:IsControler(tp)。
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c67436768.spfilter(chkc,e,tp) end
	-- 检查自己主要怪兽区是否存在可用空格（大于0）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只满足spfilter条件且可被选为对象的怪兽
		and Duel.IsExistingTarget(c67436768.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向控制者发送选择提示：“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让控制者从自己墓地选择1只满足spfilter条件的怪兽作为对象
	local g=Duel.SelectTarget(tp,c67436768.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记本次连锁的操作信息：将所选怪兽特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果的处理函数：取得对象怪兽，若仍与效果相关则守备表示特殊召唤到自己场上
function c67436768.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将目标怪兽以表侧守备表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
-- ②效果的对象过滤函数：表侧表示的「护宝炮妖」（0x155）超量怪兽
function c67436768.ovfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x155) and c:IsType(TYPE_XYZ)
end
-- ②效果的目标函数：支持对象转移校验chkc，chk==0时检查自己场上是否存在自身以外满足ovfilter条件的怪兽且自身可以作为超量素材
function c67436768.ovtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c67436768.ovfilter(chkc) and chkc~=e:GetHandler() end
	-- 检查自己怪兽区是否存在自身以外满足ovfilter条件且可作为对象的超量怪兽
	if chk==0 then return Duel.IsExistingTarget(c67436768.ovfilter,tp,LOCATION_MZONE,0,1,e:GetHandler())
		and e:GetHandler():IsCanOverlay() end
	-- 向控制者发送选择提示：“请选择效果的对象”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让控制者从自己场上选择自身以外的1只满足ovfilter条件的超量怪兽作为对象
	Duel.SelectTarget(tp,c67436768.ovfilter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	if e:GetHandler():IsLocation(LOCATION_GRAVE) then
		-- 当这张卡在墓地发动②效果时，登记离开墓地的操作信息（受王家长眠之谷等检测）
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
	end
end
-- ②效果的处理函数：若自身和对象均仍与效果相关、自身不受此效果免疫且可作为超量素材，则先将自身原有的超量素材送去墓地（规则处理），再把自身作为对象的超量素材
function c67436768.ovop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁指定的对象超量怪兽tc
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and not c:IsImmuneToEffect(e) and c:IsCanOverlay() then
		local og=c:GetOverlayGroup()
		if og:GetCount()>0 then
			-- 若这张卡在场上且持有超量素材，先将这些素材以规则原因（REASON_RULE）送去墓地
			Duel.SendtoGrave(og,REASON_RULE)
		end
		-- 将这张卡自身作为对象超量怪兽tc的超量素材叠放
		Duel.Overlay(tc,Group.FromCards(c))
	end
end

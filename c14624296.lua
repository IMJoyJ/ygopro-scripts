--超重武者装留ダブル・ホーン
-- 效果：
-- 「超重武者装留 双角」的②的效果1回合只能使用1次。
-- ①：自己主要阶段以自己场上1只「超重武者」怪兽为对象才能发动。从自己的手卡·场上把这只怪兽当作装备卡使用给那只自己怪兽装备。装备怪兽在同1次的战斗阶段中可以作2次攻击。
-- ②：这张卡的效果让这张卡装备中的场合才能发动。装备的这张卡特殊召唤。
function c14624296.initial_effect(c)
	-- 「超重武者装留 双角」的②的效果1回合只能使用1次。①：自己主要阶段以自己场上1只「超重武者」怪兽为对象才能发动。从自己的手卡·场上把这只怪兽当作装备卡使用给那只自己怪兽装备。装备怪兽在同1次的战斗阶段中可以作2次攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetTarget(c14624296.eqtg)
	e1:SetOperation(c14624296.eqop)
	c:RegisterEffect(e1)
end
-- ①效果的对象过滤函数：筛选表侧表示且卡名含有「超重武者」（0x9a）的怪兽
function c14624296.eqfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x9a)
end
-- ①效果的对象校验与发动条件检查函数：校验对象为自己场上表侧表示的「超重武者」怪兽并检查己方魔陷区空位（注意：if chkc 缺少排除自身）
function c14624296.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷/YGO304】对象转移校验缺少 and chkc~=e:GetHandler()，与同函数 Duel.IsExistingTarget / Duel.SelectTarget 排除 e:GetHandler() 不一致；当这张卡从怪兽区域发动①效果并被暗迁士等效果转移对象时，可能错误允许将对象转移到本卡自身
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c14624296.eqfilter(chkc) end
	-- 判断自己魔法与陷阱区域是否存在可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 判断自己怪兽区域是否存在至少1只除自身以外的表侧表示「超重武者」怪兽可作为装备对象
		and Duel.IsExistingTarget(c14624296.eqfilter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 提示自己选择要装备对象的「超重武者」怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从自己怪兽区域选择1只除自身以外的表侧表示「超重武者」怪兽作为对象
	Duel.SelectTarget(tp,c14624296.eqfilter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- ①效果的结算处理函数：确认自身与对象仍满足装备条件后，将自身当作装备卡装备给对象并赋予装备限制、2次攻击效果以及②效果（从装备区特召自身）；否则将自身送去墓地
function c14624296.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if c:IsLocation(LOCATION_MZONE) and c:IsFacedown() then return end
	-- 获取发动时选中的自己「超重武者」怪兽对象
	local tc=Duel.GetFirstTarget()
	-- 判断己方魔陷区是否已无空位、对象是否改变控制者、变为里侧表示或不再与本效果关联
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsControler(1-tp) or tc:IsFacedown() or not tc:IsRelateToEffect(e) then
		-- 装备不成立时，以效果为原因将这张卡送去墓地并结束处理
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将这张卡当作装备卡使用装备给目标怪兽
	Duel.Equip(tp,c,tc)
	-- （装备卡的装备对象限制：仅能装备给本次发动时选中的那只怪兽）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c14624296.eqlimit)
	e1:SetLabelObject(tc)
	c:RegisterEffect(e1)
	-- 装备怪兽在同1次的战斗阶段中可以作2次攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_EXTRA_ATTACK)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- 「超重武者装留 双角」的②的效果1回合只能使用1次。②：这张卡的效果让这张卡装备中的场合才能发动。装备的这张卡特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,14624296)
	e3:SetTarget(c14624296.sptg)
	e3:SetOperation(c14624296.spop)
	e3:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e3)
end
-- 装备限制判定函数：只允许装备给 LabelObject 记录的那只目标怪兽
function c14624296.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- ②效果的目标检查函数：检查自己怪兽区域有空位且自身可以特殊召唤，并登记特殊召唤操作信息
function c14624296.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 判断自己怪兽区域是否存在可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记当前连锁的操作信息：预计将装备状态的这张卡特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ②效果的结算处理函数：确认自身仍与效果关联后，将装备的这张卡特殊召唤到自己怪兽区域
function c14624296.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以表侧表示特殊召唤到自己怪兽区域
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end

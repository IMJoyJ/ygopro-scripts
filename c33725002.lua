--Vサラマンダー
-- 效果：
-- 这张卡召唤成功时，可以选择自己墓地1只名字带有「希望皇 霍普」的怪兽特殊召唤。自己的主要阶段时，场上的这只怪兽可以给自己的「混沌No.39 希望皇 霍普雷V」装备。这张卡装备中的场合，1回合1次，把装备怪兽1个超量素材取除才能发动。装备怪兽的效果无效，对方场上的怪兽全部破坏，给与对方基本分那个数量×1000的数值的伤害。
function c33725002.initial_effect(c)
	-- 这张卡召唤成功时，可以选择自己墓地1只名字带有「希望皇 霍普」的怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(33725002,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c33725002.sptg)
	e1:SetOperation(c33725002.spop)
	c:RegisterEffect(e1)
	-- 自己的主要阶段时，场上的这只怪兽可以给自己的「混沌No.39 希望皇 霍普雷V」装备。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(33725002,1))  --"装备"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCategory(CATEGORY_EQUIP)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(c33725002.eqtg)
	e2:SetOperation(c33725002.eqop)
	c:RegisterEffect(e2)
	-- 这张卡装备中的场合，1回合1次，把装备怪兽1个超量素材取除才能发动。装备怪兽的效果无效，对方场上的怪兽全部破坏，给与对方基本分那个数量×1000的数值的伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(33725002,2))  --"破坏并伤害"
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1)
	e3:SetCost(c33725002.descost)
	e3:SetTarget(c33725002.destg)
	e3:SetOperation(c33725002.desop)
	c:RegisterEffect(e3)
end
-- 定义特殊召唤过滤函数，筛选卡名带有「希望皇 霍普」（0x107f）且能被此效果以无视条件=false、无视苏生限制=false的方式特殊召唤的卡。
function c33725002.spfilter(c,e,tp)
	return c:IsSetCard(0x107f) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- e1的目标函数，在检查既有对象合法性（chkc）或发动条件（chk==0）及选取对象阶段，校验并选择自己墓地1只满足spfilter条件的「希望皇 霍普」怪兽。
function c33725002.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c33725002.spfilter(chkc,e,tp) end
	-- 发动前检查（chk==0）：确认自己主要怪兽区仍有至少1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并且确认自己墓地中存在至少1张满足spfilter条件且可作为该效果对象的「希望皇 霍普」怪兽。
		and Duel.IsExistingTarget(c33725002.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向当前玩家发送选择提示，界面显示「请选择要特殊召唤的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1张满足spfilter条件的卡作为本效果的取对象目标。
	local g=Duel.SelectTarget(tp,c33725002.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置操作信息，声明本效果将特殊召唤刚才选中的1张目标卡。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- e1的效果处理函数，获取发动时选取的目标卡，若该卡仍与本效果保持联系（未离场等），则将其表侧表示特殊召唤到自己场上。
function c33725002.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第一个对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将目标卡以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义装备对象过滤函数，筛选表侧表示且卡号为66970002（「混沌No.39 希望皇 霍普雷V」）的怪兽。
function c33725002.eqfilter(c)
	return c:IsFaceup() and c:IsCode(66970002)
end
-- e2的目标函数，验证并选取自己场上1只表侧表示的「混沌No.39 希望皇 霍普雷V」作为装备对象，同时检查魔陷区是否有空位。
function c33725002.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c33725002.eqfilter(chkc) end
	-- 发动前检查（chk==0）：确认自己魔法与陷阱区至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 并且确认自己怪兽区存在至少1只满足eqfilter条件且可作为对象的「混沌No.39 希望皇 霍普雷V」。
		and Duel.IsExistingTarget(c33725002.eqfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向当前玩家发送选择提示，界面显示「请选择要装备的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从自己怪兽区选择1只满足eqfilter条件的「混沌No.39 希望皇 霍普雷V」作为装备对象。
	Duel.SelectTarget(tp,c33725002.eqfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- e2的效果处理函数，确认自身仍表侧在场且与效果有联系后，检查魔陷区空位及对象合法性；不合法则将自身送去墓地，合法则装备给目标怪兽并注册装备限制效果。
function c33725002.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	-- 获取发动时选取的装备目标卡。
	local tc=Duel.GetFirstTarget()
	-- 判断效果处理时自己魔陷区是否已无空位，或目标怪兽是否已转移到对方场上、变为里侧表示或不再与本效果有联系。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsControler(1-tp) or tc:IsFacedown() or not tc:IsRelateToEffect(e) then
		-- 若无法完成装备，将此卡作为效果处理送去墓地。
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将此卡作为己方的装备卡装备到目标怪兽上。
	Duel.Equip(tp,c,tc)
	-- 给此卡注册装备限制效果（EFFECT_EQUIP_LIMIT），使其仅能装备给本次选定的那只目标怪兽（标准重置且不会被无效）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c33725002.eqlimit)
	e1:SetLabelObject(tc)
	c:RegisterEffect(e1)
end
-- 装备限制的值判定函数，仅当待检查的装备对象等于此前保存的目标卡（LabelObject）时返回true。
function c33725002.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- e3的发动代价函数，检查此卡当前是否存在装备怪兽且其可被取除1个超量素材；支付代价时从装备怪兽取除1个超量素材。
function c33725002.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:GetEquipTarget() and c:GetEquipTarget():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	c:GetEquipTarget():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- e3的目标函数，检查对方场上是否存在至少1只怪兽，并设置破坏对方全部怪兽及按数量×1000给予对方伤害的操作信息。
function c33725002.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认对方怪兽区存在至少1只怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_MZONE,1,nil) end
	-- 获取对方怪兽区的所有怪兽组成的卡片组。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
	-- 设置操作信息，声明本效果将破坏对方怪兽区的全部怪兽。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	-- 设置操作信息，声明本效果将给予对方（当前对方怪兽数量×1000）点伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,g:GetCount()*1000)
end
-- e3的效果处理函数，先使装备怪兽的效果无效（注意：此处e2缺少SetValue(RESET_TURN_SET)，属真实脚本缺陷，详见对应行注释），再破坏对方场上所有怪兽，最后若实际破坏了至少1只怪兽则给与对方破坏数量×1000的伤害。
function c33725002.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ec=c:GetEquipTarget()
	if ec then
		-- 装备怪兽的效果无效。（注册EFFECT_DISABLE单卡无效效果，标准重置。）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		ec:RegisterEffect(e1)
		-- 装备怪兽的效果无效。（注册EFFECT_DISABLE_EFFECT单卡无效效果，但【脚本缺陷/YGO307】缺少e2:SetValue(RESET_TURN_SET)，在ocgcore派生EFFECT_DISABLE_CHAIN时重置标志将不含RESET_TURN_SET，怪兽变为里侧表示时可能无法正确重置无效状态。）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实脚本缺陷/YGO307】此处为装备怪兽注册EFFECT_DISABLE_EFFECT时缺少e2:SetValue(RESET_TURN_SET)。依据ocgcore源码（processor.cpp第2067、4115行），卡片受EFFECT_DISABLE_EFFECT影响发动效果时，引擎会创建EFFECT_DISABLE_CHAIN并以RESET_EVENT | deffect->get_value()作为reset_flag；缺少SetValue(RESET_TURN_SET)时get_value()为0，衍生的无效效果不含RESET_TURN_SET，怪兽变为里侧表示时可能无法正确重置无效状态。正确写法应补加e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		ec:RegisterEffect(e2)
	end
	-- 获取结算时对方怪兽区的所有怪兽组成的卡片组。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
	-- 以效果原因破坏对方怪兽区的全部怪兽，并记录实际破坏的数量。
	local ct=Duel.Destroy(g,REASON_EFFECT)
	if ct>0 then
		-- 以效果原因给予对方等于（实际破坏数量×1000）点数值的伤害。
		Duel.Damage(1-tp,ct*1000,REASON_EFFECT)
	end
end

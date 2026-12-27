--ミミグル・スローン
-- 效果：
-- 1星「迷拟宝箱鬼」怪兽×2
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：把这张卡1个超量素材取除才能发动。从自己的手卡·卡组·墓地把1只「迷拟宝箱鬼·领主」特殊召唤。
-- ②：自己·对方的主要阶段，以自己场上1只「迷拟宝箱鬼·领主」为对象才能发动。这张卡当作攻击力上升1000的装备魔法卡使用给那只怪兽装备。那之后，可以让最多有这张卡持有的超量素材数量的场上的卡回到手卡。
local s,id,o=GetID()
-- 注册卡片「迷拟宝箱鬼·王座」的卡名引用列表、超量召唤手续（1星「迷拟宝箱鬼」怪兽×2）、复苏限制，以及①特召效果e1与②装备并弹卡效果e2（共用同一回合1次id限制）。
function s.initial_effect(c)
	-- 记录本卡文本记载了卡号55537983（迷拟宝箱鬼·领主）。
	aux.AddCodeList(c,55537983)
	-- 添加超量召唤手续：使用2只1星的「迷拟宝箱鬼」（0x1b7）怪兽进行叠放。
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0x1b7),1,2)
	c:EnableReviveLimit()
	-- ①：把这张卡1个超量素材取除才能发动。从自己的手卡·卡组·墓地把1只「迷拟宝箱鬼·领主」特殊召唤。（与②共用这个卡名的1回合1次限制）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：自己·对方的主要阶段，以自己场上1只「迷拟宝箱鬼·领主」为对象才能发动。这张卡当作攻击力上升1000的装备魔法卡使用给那只怪兽装备。那之后，可以让最多有这张卡持有的超量素材数量的场上的卡回到手卡。（与①共用这个卡名的1回合1次限制）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"装备"
	e2:SetCategory(CATEGORY_EQUIP+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.eqcon)
	e2:SetTarget(s.eqtg)
	e2:SetOperation(s.eqop)
	c:RegisterEffect(e2)
end
-- 效果①的代价函数spcost：检查并取除自身1个超量素材作为发动代价。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 定义特召筛选函数spfilter：检查卡片卡号是否为55537983（迷拟宝箱鬼·领主）且能以表侧表示特殊召唤。
function s.spfilter(c,e,tp)
	return c:IsCode(55537983) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
-- 效果①的目标检查函数sptg：检查自己怪兽区是否有空位，且手卡·卡组·墓地是否存在可特召的「迷拟宝箱鬼·领主」。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）自己怪兽区是否至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动前检查（chk==0）自己卡组·手卡·墓地是否至少存在1只满足spfilter的怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置当前连锁的特殊召唤操作信息，预计从自己卡组·手卡·墓地特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE)
end
-- 效果①的处理函数spop：检查怪兽区空位，受王家长眠之谷限制过滤后从手卡·卡组·墓地选1只「迷拟宝箱鬼·领主」表侧特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时再次确认自己怪兽区仍有空位，否则直接中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向tp发送选择提示消息HINTMSG_SPSUMMON（请选择要特殊召唤的卡）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让tp从自己卡组·手卡·墓地选择1只满足spfilter且不受王家长眠之谷影响（aux.NecroValleyFilter）的怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if tc then
		-- 将选中的怪兽tc以表侧表示特殊召唤到自己场上（无视条件false、无视苏生限制false）。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 效果②的发动条件函数eqcon：限定仅在主要阶段1或主要阶段2才能发动。
function s.eqcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前阶段是否为主要阶段1（PHASE_MAIN1）或主要阶段2（PHASE_MAIN2）。
	return Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2
end
-- 定义装备对象筛选函数eqfilter：检查卡片卡号是否为55537983（迷拟宝箱鬼·领主）。
function s.eqfilter(c)
	return c:IsCode(55537983)
end
-- 效果②的对象选择函数eqtg：校验对象转移、检查魔陷区空位及自己场上是否存在自身以外的「迷拟宝箱鬼·领主」。
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验if chkc then缺少chkc~=e:GetHandler()自身排除条件，与同函数IsExistingTarget/SelectTarget排除e:GetHandler()不一致；在卡片名被改变为「迷拟宝箱鬼·领主」等极端场合，暗迁士等转移对象效果可能将对象转移到本卡自身导致非法装备自己，应改为补充and chkc~=e:GetHandler()。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.eqfilter(chkc) end
	-- 发动前检查（chk==0）自己魔陷区是否至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动前检查（chk==0）自己怪兽区是否存在自身以外满足eqfilter的「迷拟宝箱鬼·领主」作为对象。
		and Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向tp发送选择提示消息HINTMSG_EQUIP（请选择要装备的卡）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让tp从自己怪兽区选择1只自身以外的「迷拟宝箱鬼·领主」作为装备对象。
	Duel.SelectTarget(tp,s.eqfilter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置当前连锁的装备操作信息（CATEGORY_EQUIP），对象为这张卡自身。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 效果②的处理函数eqop：先记录自身超量素材数，再将自身作为装备魔法卡装备给对象怪兽并赋予攻击力上升1000效果；那之后若素材数大于0且场上有可回手卡的卡，可选择最多素材数量的卡回到手卡。
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	local ct=c:GetOverlayCount()
	-- 获取当前连锁的装备对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	-- 检查魔陷区是否已无空位、自身控制权是否转移到对方、对象是否变成里侧表示或已不再与本效果关联。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or c:GetControler()==1-tp or tc:IsFacedown() or not tc:IsRelateToEffect(e) then
		-- 上述任一条件不满足无法装备时，以效果原因将这张卡送去墓地。
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将这张卡作为装备卡装备给tc；若装备失败则中止后续处理。
	if not Duel.Equip(tp,c,tc) then return end
	-- 给装备后的这张卡注册装备限制效果（EFFECT_EQUIP_LIMIT），使其只能装备给对象怪兽tc（不可被无效）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(s.eqlimit)
	e1:SetLabelObject(tc)
	c:RegisterEffect(e1)
	-- 这张卡当作攻击力上升1000的装备魔法卡使用（赋予装备对象EFFECT_UPDATE_ATTACK +1000）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(1000)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e2)
	-- 判断装备前记录的超量素材数ct是否大于0、双方场上是否存在可回手卡的卡，并询问tp是否让卡回到手卡。
	if ct>0 and Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否让卡回到手卡？"
		-- 向tp发送选择提示消息HINTMSG_RTOHAND（请选择要返回手牌的卡）。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
		-- 让tp从双方场上选择1～ct张可返回手卡的卡。
		local sg=Duel.SelectMatchingCard(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,ct,nil)
		if #sg>0 then
			-- 插入Duel.BreakEffect()，使后续回手卡处理与前面的装备处理视为不同时处理。
			Duel.BreakEffect()
			-- 向双方高亮显示被选中的待回手卡的卡片sg。
			Duel.HintSelection(sg)
			-- 以效果原因将选中的卡片sg返回各自持有者的手卡。
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
		end
	end
end
-- 装备限制判定函数eqlimit：仅当目标怪兽c等于此前记录的装备对象tc时允许维持装备。
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end

--法典の大賢者クロウリー
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：从手卡以及自己场上的表侧表示怪兽之中把1只魔法师族怪兽送去墓地才能发动。这张卡从手卡特殊召唤。
-- ②：宣言1个属性才能发动。这张卡直到回合结束时变成宣言的属性。
-- ③：把墓地的这张卡除外，以自己场上1只「大贤者」怪兽为对象才能发动。从自己墓地选1只4星以外的「大贤者」怪兽当作装备卡使用给作为对象的怪兽装备。
function c9505425.initial_effect(c)
	-- ①：从手卡以及自己场上的表侧表示怪兽之中把1只魔法师族怪兽送去墓地才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(9505425,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,9505425)
	e1:SetCost(c9505425.spcost)
	e1:SetTarget(c9505425.sptg)
	e1:SetOperation(c9505425.spop)
	c:RegisterEffect(e1)
	-- ②：宣言1个属性才能发动。这张卡直到回合结束时变成宣言的属性。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(9505425,1))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,9505426)
	e2:SetTarget(c9505425.atttg)
	e2:SetOperation(c9505425.attop)
	c:RegisterEffect(e2)
	-- ③：把墓地的这张卡除外，以自己场上1只「大贤者」怪兽为对象才能发动。从自己墓地选1只4星以外的「大贤者」怪兽当作装备卡使用给作为对象的怪兽装备。【真实缺陷·YGO382】c9505425.eqfilter缺少not c:IsForbidden()校验且eqop第94行直接Duel.Equip，违背禁止令裁定（fid=14185）。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(9505425,2))
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,9505427)
	-- 设置③效果的发动代价为将墓地中的这张卡除外（aux.bfgcost）。
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(c9505425.eqtg)
	e3:SetOperation(c9505425.eqop)
	c:RegisterEffect(e3)
end
-- 定义①效果的代价过滤函数：筛选手卡中的怪兽或自己场上的表侧表示怪兽，须为魔法师族、可作为代价送去墓地，且该卡离场后己方怪兽区仍有至少1个可用空位。
function c9505425.costfilter(c,tp)
	return (c:IsFaceup() or c:IsLocation(LOCATION_HAND)) and c:IsRace(RACE_SPELLCASTER)
		-- 确认该卡可以作为发动代价送去墓地，并且假设该卡离场后自己怪兽区至少有1个空位用于特殊召唤这张卡。
		and c:IsAbleToGraveAsCost() and Duel.GetMZoneCount(tp,c)>0
end
-- ①效果的代价函数：确认存在除自身外的合规魔法师族怪兽后，提示玩家选择1只并作为代价送去墓地。
function c9505425.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：判断自己手卡·场上是否存在除这张卡自身外满足costfilter条件的魔法师族怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c9505425.costfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,e:GetHandler(),tp) end
	-- 向发动玩家发送选择提示信息：“请选择要送去墓地的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己手卡·场上（除这张卡自身外）选择1只满足costfilter条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,c9505425.costfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,e:GetHandler(),tp)
	-- 将选中的怪兽作为代价（REASON_COST）送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- ①效果的对象/处理检查函数：检查自身能否被特殊召唤，并登记特殊召唤的操作信息。
function c9505425.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向连锁登记操作信息：预计将这张卡特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：确认这张卡仍与当前效果相关联后，将其从手卡表侧表示特殊召唤到自己场上。
function c9505425.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以表侧表示特殊召唤到自己场上（不无视召唤条件与苏生限制）。
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
-- ②效果的发动时处理函数：提示玩家宣言1个与当前属性不同的属性，并用SetLabel记录下来供效果处理时使用。
function c9505425.atttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 向发动玩家发送属性宣言提示信息：“请选择要宣言的属性”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATTRIBUTE)  --"请选择要宣言的属性"
	-- 让玩家从排除这张卡当前属性后的所有属性中宣言1个属性。
	local aat=Duel.AnnounceAttribute(tp,1,ATTRIBUTE_ALL&~e:GetHandler():GetAttribute())
	e:SetLabel(aat)
end
-- ②效果的处理函数：若这张卡仍与当前效果相关联且处于表侧表示，则为其注册直到回合结束时变更为所宣言属性的单体持续效果。
function c9505425.attop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 这张卡直到回合结束时变成宣言的属性。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_ATTRIBUTE)
		e1:SetValue(e:GetLabel())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
-- 定义③效果的对象过滤函数：筛选表侧表示的「大贤者」怪兽。
function c9505425.tgfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x150)
end
-- 定义③效果的装备怪兽过滤函数：筛选4星以外的「大贤者」怪兽。【真实缺陷·YGO382】此处漏写and not c:IsForbidden()校验，导致被禁止令宣言的怪兽也会被视为合法候选，并在eqop中绕过限制被强行装备到场上。
function c9505425.eqfilter(c)
	return c:IsSetCard(0x150) and c:IsType(TYPE_MONSTER) and not c:IsLevel(4)
end
-- ③效果的对象检查函数：确认己方魔陷区有空位、场上有可取对象的「大贤者」怪兽、墓地有除自身外可作为装备卡的4星以外的「大贤者」怪兽。
function c9505425.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c9505425.tgfilter(chkc) end
	-- 发动前检查（chk==0）：先判断自己魔法与陷阱区域是否至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 同时检查自己怪兽区是否存在可成为效果对象的表侧表示「大贤者」怪兽。
		and Duel.IsExistingTarget(c9505425.tgfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 同时检查自己墓地是否存在除这张卡自身外满足eqfilter条件的4星以外的「大贤者」怪兽。
		and Duel.IsExistingMatchingCard(c9505425.eqfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
	-- 向发动玩家发送选择提示信息：“请选择要装备的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从自己怪兽区选择1只表侧表示的「大贤者」怪兽作为效果对象。
	Duel.SelectTarget(tp,c9505425.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ③效果的处理函数：若对象怪兽仍相关联且表侧表示、己方魔陷区仍有空位，则从墓地选1只符合条件且不受王家长眠之谷影响的4星以外「大贤者」怪兽，当作装备卡装备给对象怪兽并注册装备限制。
function c9505425.eqop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取③效果在发动时所选取的1只「大贤者」怪兽对象。
	local tc=Duel.GetFirstTarget()
	-- 再次确认对象怪兽仍与当前效果相关联、保持表侧表示，且自己魔陷区至少有1个空位。
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		-- 向发动玩家发送选择提示信息：“请选择要装备的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 从自己墓地选择1只满足eqfilter且通过aux.NecroValleyFilter校验的4星以外的「大贤者」怪兽。
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c9505425.eqfilter),tp,LOCATION_GRAVE,0,1,1,nil)
		local ec=g:GetFirst()
		if ec then
			-- 将选中的墓地怪兽作为装备卡装备给对象怪兽，若失败则终止处理。【真实缺陷·YGO382】ocgcore/operations.cpp的field::equip不检查STATUS_FORBIDDEN，且官方FAQ（fid=14185）裁定禁止令宣言的卡不能作为装备卡从场外置入场上；因eqfilter漏写not c:IsForbidden()，会导致受禁止令影响的卡被错误置入场上装备。正确思路是在c9505425.eqfilter中补充and not c:IsForbidden()。
			if not Duel.Equip(tp,ec,tc) then return end
			-- 当作装备卡使用给作为对象的怪兽装备。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetLabelObject(tc)
			e1:SetValue(c9505425.eqlimit)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			ec:RegisterEffect(e1)
		end
	end
end
-- 装备限制判定函数：该装备卡只能装备给记录在LabelObject中的那只对象怪兽。
function c9505425.eqlimit(e,c)
	return c==e:GetLabelObject()
end

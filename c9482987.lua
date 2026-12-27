--聖魔の大賢者エンディミオン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己场上1只「大贤者」怪兽为对象才能发动。从额外卡组选1只「大贤者」怪兽当作装备卡使用给作为对象的怪兽装备。
-- ②：以自己场上1张表侧表示的魔法卡为对象才能发动。那张卡破坏，自己从卡组抽1张。那之后，选1张手卡回到卡组最下面。
function c9482987.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：以自己场上1只「大贤者」怪兽为对象才能发动。从额外卡组选1只「大贤者」怪兽当作装备卡使用给作为对象的怪兽装备。【缺陷提示】eqfilter缺少not c:IsForbidden()校验，详见第48行诊断。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(9482987,0))  --"从额外卡组选1只「大贤者」怪兽装备"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,9482987)
	e1:SetTarget(c9482987.eqtg)
	e1:SetOperation(c9482987.eqop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：以自己场上1张表侧表示的魔法卡为对象才能发动。那张卡破坏，自己从卡组抽1张。那之后，选1张手卡回到卡组最下面。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(9482987,1))  --"从卡组抽1张，选1张手卡回到卡组最下面"
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DRAW+CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,9482988)
	e2:SetTarget(c9482987.drtg)
	e2:SetOperation(c9482987.drop)
	c:RegisterEffect(e2)
end
-- 定义①效果的取对象过滤函数：要求是自己场上表侧表示的「大贤者」(0x150)怪兽。
function c9482987.tgfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x150)
end
-- 定义①效果的额外卡组装备卡过滤函数：要求是「大贤者」(0x150)怪兽。【真实缺陷 / YGO382】此处缺少and not c:IsForbidden()校验，导致被「禁止令」宣言的怪兽仍会被视为合法候选（ocgcore field::equip不检STATUS_FORBIDDEN，违背官方裁定fid=14185）。
function c9482987.eqfilter(c)
	return c:IsSetCard(0x150) and c:IsType(TYPE_MONSTER)
end
-- 定义①效果的目标函数：发动检查时要求自己魔陷区有空位、自己怪兽区有表侧表示「大贤者」怪兽，且额外卡组有满足eqfilter的「大贤者」怪兽。
function c9482987.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c9482987.tgfilter(chkc) end
	-- 检查自己魔法与陷阱区域是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己怪兽区域是否存在可取对象的表侧表示「大贤者」怪兽。
		and Duel.IsExistingTarget(c9482987.tgfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 检查额外卡组是否存在满足eqfilter的「大贤者」怪兽（注：因eqfilter漏判IsForbidden，若额外卡组仅剩被「禁止令」宣言的怪兽时也会错误允许发动）。
		and Duel.IsExistingMatchingCard(c9482987.eqfilter,tp,LOCATION_EXTRA,0,1,nil) end
	-- 向玩家tp发送选择装备对象的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家tp选择自己怪兽区域1只表侧表示的「大贤者」怪兽作为对象。
	Duel.SelectTarget(tp,c9482987.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 定义①效果的处理函数：若对象仍在场且表侧、自己魔陷区有空位，则从额外卡组选1只「大贤者」怪兽作为装备卡装备给目标，并赋予其仅限该目标的装备限制效果。
function c9482987.eqop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的装备目标怪兽。
	local tc=Duel.GetFirstTarget()
	-- 确认目标怪兽仍与效果有联系且表侧表示，并且自己魔法与陷阱区域仍有空位。
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		-- 向玩家tp发送选择装备卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 让玩家tp从额外卡组选择1只满足eqfilter的「大贤者」怪兽准备作为装备卡装备。
		local g=Duel.SelectMatchingCard(tp,c9482987.eqfilter,tp,LOCATION_EXTRA,0,1,1,nil)
		local ec=g:GetFirst()
		if ec then
			-- 【真实缺陷 / YGO382】将场外（额外卡组）的ec通过Duel.Equip置入场上装备，但eqfilter缺少not c:IsForbidden()校验。经核查ocgcore operations.cpp中field::equip不检查STATUS_FORBIDDEN，官方裁定fid=14185明确规定受「禁止令」宣言的卡不能从场外以装备卡扱置入场上（唯一候选被宣言时连发动都不允许）。正确做法是在eqfilter中补充and not c:IsForbidden()。
			if not Duel.Equip(tp,ec,tc) then return end
			-- 给被装备的怪兽ec注册不可无效的EFFECT_EQUIP_LIMIT单卡效果，限定其只能装备给目标怪兽tc。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetLabelObject(tc)
			e1:SetValue(c9482987.eqlimit)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			ec:RegisterEffect(e1)
		end
	end
end
-- 定义装备对象限制函数：仅当待装备怪兽等于LabelObject中保存的目标怪兽tc时返回true。
function c9482987.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- 定义②效果的破坏对象过滤函数：要求是表侧表示的魔法卡。
function c9482987.desfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SPELL)
end
-- 定义②效果的目标函数：发动检查时要求自己场上有表侧表示的魔法卡，且玩家tp可以抽1张卡。
function c9482987.drtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(tp) and c9482987.desfilter(chkc) end
	-- 检查自己场上是否存在表侧表示的魔法卡可作为破坏对象。
	if chk==0 then return Duel.IsExistingTarget(c9482987.desfilter,tp,LOCATION_ONFIELD,0,1,nil)
		-- 检查玩家tp是否可以效果抽1张卡。
		and Duel.IsPlayerCanDraw(tp,1) end
	-- 向玩家tp发送选择破坏对象的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家tp选择自己场上1张表侧表示的魔法卡作为当前连锁对象。
	local g=Duel.SelectTarget(tp,c9482987.desfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
	-- 登记当前连锁的破坏操作信息（目标为选中的表侧表示魔法卡g）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 登记当前连锁的抽卡操作信息（玩家tp从卡组抽1张）。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
	-- 登记当前连锁的回卡组操作信息（预计将1张手卡返回卡组）。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND)
end
-- 定义②效果的处理函数：若目标仍与效果有联系，破坏目标后抽1张卡；若随后手卡存在可回卡组的卡，则中断效果并选1张手卡放回卡组最下面。
function c9482987.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的破坏对象魔法卡。
	local tc=Duel.GetFirstTarget()
	-- 确认目标仍与效果有联系，破坏该卡成功且自己实际抽了1张卡。
	if tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)~=0 and Duel.Draw(tp,1,REASON_EFFECT)~=0
		-- 检查自己手卡中是否存在至少1张可返回卡组的卡。
		and Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,nil) then
		-- 调用Duel.BreakEffect中断效果，使破坏抽卡与随后的回卡组视为不同时处理。
		Duel.BreakEffect()
		-- 向玩家tp发送选择返回卡组卡片的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		-- 让玩家tp从手卡中选择1张可返回卡组的卡。
		local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,1,nil)
		-- 以效果原因将选中的1张手卡放回原持有者卡组的最下面(SEQ_DECKBOTTOM)。
		Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
	end
end

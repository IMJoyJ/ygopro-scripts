--結晶の大賢者サンドリヨン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤成功的场合，可以从以下效果选择1个发动。
-- ●从卡组把1张「大贤者」魔法·陷阱卡加入手卡。
-- ●选除外的1只自己的4星以下的魔法师族怪兽回到墓地。
-- ②：把墓地的这张卡除外，以自己场上1只「大贤者」怪兽为对象才能发动。从自己墓地选1只4星以外的「大贤者」怪兽当作装备卡使用给作为对象的怪兽装备。
function c72498838.initial_effect(c)
	-- ①：这张卡召唤·特殊召唤成功的场合，可以从以下效果选择1个发动。●从卡组把1张「大贤者」魔法·陷阱卡加入手卡。●选除外的1只自己的4星以下的魔法师族怪兽回到墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,72498838)
	e1:SetTarget(c72498838.target)
	e1:SetOperation(c72498838.operation)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：把墓地的这张卡除外，以自己场上1只「大贤者」怪兽为对象才能发动。从自己墓地选1只4星以外的「大贤者」怪兽当作装备卡使用给作为对象的怪兽装备。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(72498838,2))
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,72498839)
	-- 效果②的发动代价：将墓地的这张卡自身除外（aux.bfgcost）
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(c72498838.eqtg)
	e3:SetOperation(c72498838.eqop)
	c:RegisterEffect(e3)
end
-- 检索过滤函数：筛选卡组中可加入手卡的「大贤者」(0x150)魔法·陷阱卡
function c72498838.thfilter(c)
	return c:IsSetCard(0x150) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
-- 回墓过滤函数：筛选除外区中表侧表示、等级4以下的魔法师族怪兽
function c72498838.rtfilter(c)
	return c:IsFaceup() and c:IsLevelBelow(4) and c:IsRace(RACE_SPELLCASTER)
end
-- 效果①的Target函数：判定两个分支各自是否满足发动条件，由玩家选择1个分支（仅1个满足时自动确认）并动态设置对应的Category与OperationInfo
function c72498838.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		local sel=0
		-- 检查卡组中是否存在符合thfilter的「大贤者」魔陷卡，存在则将标志位sel加1
		if Duel.IsExistingMatchingCard(c72498838.thfilter,tp,LOCATION_DECK,0,1,nil) then sel=sel+1 end
		-- 检查除外区中是否存在符合rtfilter的表侧4星以下魔法师族怪兽，存在则将标志位sel加2
		if Duel.IsExistingMatchingCard(c72498838.rtfilter,tp,LOCATION_REMOVED,0,1,nil) then sel=sel+2 end
		e:SetLabel(sel)
		return sel~=0
	end
	local sel=e:GetLabel()
	if sel==3 then
		-- 向己方发送提示消息：请选择要发动的效果
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EFFECT)  --"请选择要发动的效果"
		-- 当两个分支均满足(sel==3)时，让己方选择发动哪一个效果分支并记录选项编号
		sel=Duel.SelectOption(tp,aux.Stringid(72498838,0),aux.Stringid(72498838,1))+1  --"从卡组把1张「大贤者」魔法·陷阱卡加入手卡/选除外的1只自己的4星以下的魔法师族怪兽回到墓地"
	elseif sel==1 then
		-- 仅检索分支满足(sel==1)时，显示并确认选项0（从卡组把1张「大贤者」魔法·陷阱卡加入手卡）
		Duel.SelectOption(tp,aux.Stringid(72498838,0))  --"从卡组把1张「大贤者」魔法·陷阱卡加入手卡"
	else
		-- 仅回墓分支满足(sel==2)时，显示并确认选项1（选除外的1只自己的4星以下的魔法师族怪兽回到墓地）
		Duel.SelectOption(tp,aux.Stringid(72498838,1))  --"选除外的1只自己的4星以下的魔法师族怪兽回到墓地"
	end
	e:SetLabel(sel)
	if sel==1 then
		e:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
		-- 为检索分支设置当前连锁的加入手卡操作信息：预计从自己卡组将1张卡加入手卡
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	else
		e:SetCategory(CATEGORY_TOGRAVE)
		-- 为回墓分支设置当前连锁的送去墓地操作信息：预计从自己除外区将1只怪兽返回墓地
		Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_REMOVED)
	end
end
-- 效果①的Operation函数：根据发动时记录的分支sel执行对应处理（检索「大贤者」魔陷或将除外怪兽回墓）
function c72498838.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local sel=e:GetLabel()
	if sel==1 then
		-- 向己方发送提示消息：请选择要加入手牌的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 从自己卡组选择1张符合thfilter的「大贤者」魔法·陷阱卡
		local g=Duel.SelectMatchingCard(tp,c72498838.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			-- 以效果原因将选中的卡加入己方手卡
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 向对方1-tp确认刚刚加入手卡的卡
			Duel.ConfirmCards(1-tp,g)
		end
	else
		-- 向己方发送提示消息：请选择要送去墓地的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		-- 从自己除外区选择1只符合rtfilter的表侧4星以下魔法师族怪兽
		local g=Duel.SelectMatchingCard(tp,c72498838.rtfilter,tp,LOCATION_REMOVED,0,1,1,nil)
		if #g>0 then
			-- 以效果+回到墓地原因(REASON_EFFECT+REASON_RETURN)将选中的除外怪兽放回墓地
			Duel.SendtoGrave(g,REASON_EFFECT+REASON_RETURN)
		end
	end
end
-- 装备对象过滤函数：筛选自己场上表侧表示的「大贤者」(0x150)怪兽
function c72498838.tgfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x150)
end
-- 装备卡过滤函数：筛选自己墓地中4星以外的「大贤者」(0x150)怪兽（【缺陷】缺少not c:IsForbidden()校验，见id=36）
function c72498838.eqfilter(c)
	return c:IsSetCard(0x150) and c:IsType(TYPE_MONSTER) and not c:IsLevel(4)
end
-- 效果②的Target函数：检查自己魔陷区有空位、场上有「大贤者」怪兽且墓地有除自身外可装备的4星以外「大贤者」怪兽
function c72498838.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c72498838.tgfilter(chkc) end
	-- 发动前检查自己魔法与陷阱区域是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 确认自己怪兽区域存在至少1只符合tgfilter的表侧表示「大贤者」怪兽可作为对象
		and Duel.IsExistingTarget(c72498838.tgfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 确认自己墓地存在至少1只除本卡自身外符合eqfilter的4星以外「大贤者」怪兽
		and Duel.IsExistingMatchingCard(c72498838.eqfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
	-- 向己方发送提示消息：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 选择自己场上1只符合tgfilter的表侧表示「大贤者」怪兽作为对象
	Duel.SelectTarget(tp,c72498838.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 效果②的Operation函数：若对象仍在场且魔陷区有空位，从自己墓地选1只4星以外的「大贤者」怪兽（受王谷检查）装备给对象并附加装备对象限制
function c72498838.eqop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的目标「大贤者」怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 确认tc仍与效果相关联且为表侧表示，同时自己魔法与陷阱区域仍有空位
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		-- 向己方发送提示消息：请选择要装备的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 从自己墓地选择1只符合eqfilter且不受王家长眠之谷效果限制的4星以外「大贤者」怪兽
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c72498838.eqfilter),tp,LOCATION_GRAVE,0,1,1,nil)
		local ec=g:GetFirst()
		if ec then
			-- 将选中的墓地怪兽ec当作装备卡装备给对象tc。【真实脚本缺陷/YGO382】eqfilter与Duel.Equip前缺少not c:IsForbidden()校验。ocgcore的field::equip与CheckEquipTarget均不检查STATUS_FORBIDDEN，若墓地该怪兽受「禁止令」等效果禁止使用，仍会被非法当作装备卡置入魔陷区（违背禁止令裁定fid=14185/14310）。修复思路：在eqfilter中追加and not c:IsForbidden()。
			if not Duel.Equip(tp,ec,tc) then return end
			-- 为该装备卡注册EFFECT_EQUIP_LIMIT（不可被无效，离场/标准重置），限定其只能装备给这次效果指定的对象tc
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetLabelObject(tc)
			e1:SetValue(c72498838.eqlimit)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			ec:RegisterEffect(e1)
		end
	end
end
-- 装备限制的Value函数：仅当被判定怪兽c等于LabelObject记录的目标怪兽tc时返回true
function c72498838.eqlimit(e,c)
	return c==e:GetLabelObject()
end

--閃光の封殺剣
local s,id,o=GetID()
-- 注册这张卡的发动效果：随机除外对方1张手卡并在下个准备阶段返回，盖放发动时追加按怪兽等级除外同名卡或检索高星怪兽的效果
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：随机选对方1张手卡表侧除外，并在下个回合的准备阶段回到对方手卡。把盖放的这张卡发动且怪兽被除外的场合，可以根据那个等级适用以下效果。●4星以下：对方手卡·卡组·墓地的同名卡全部除外。●5星以上：从卡组把属性·种族·等级之中至少有1个与那只怪兽相同的1只5星以上怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_DRAW_PHASE+TIMING_END_PHASE)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 发动时的目标检查与状态标记：确认对方有可除外手卡，若非从手卡发动则标记Label=1并更新效果分类
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方手卡是否存在至少1张可被除外的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_HAND,1,nil) end
	local c=e:GetHandler()
	e:SetLabel(0)
	if not c:IsStatus(STATUS_ACT_FROM_HAND) and e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		if e:IsCostChecked() then
			e:SetCategory(CATEGORY_REMOVE+CATEGORY_SEARCH+CATEGORY_TOHAND)
		end
		e:SetLabel(1)
	else
		if e:IsCostChecked() then
			e:SetCategory(CATEGORY_REMOVE)
		end
	end
	-- 设置本次效果操作信息为除外对方1张手卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_HAND)
end
-- 过滤函数：筛选卡号为code且可被除外的卡
function s.rmfilter(c,code)
	return c:IsCode(code) and c:IsAbleToRemove()
end
-- 过滤函数：筛选对方手卡·卡组中非公开或卡号为code且可被玩家p除外的卡
function s.rmfilter2(c,code,p)
	return (not c:IsPublic() or c:IsCode(code)) and c:IsAbleToRemove(p)
end
-- 过滤函数：筛选属性、种族或等级中至少1项与rc相同，且等级5以上并可加入手卡的怪兽
function s.thfilter(c,rc)
	return (c:IsAttribute(rc:GetAttribute())
		or c:IsRace(rc:GetRace()) or c:IsLevel(rc:GetLevel()))
		and c:IsLevelAbove(5) and c:IsAbleToHand()
end
-- 发动处理函数：随机除外对方1张手卡，注册下个准备阶段回手效果，并在盖放发动且除外怪兽时按等级执行追加效果
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方全部手卡组成的卡片组
	local g=Duel.GetFieldGroup(1-tp,LOCATION_HAND,0)
	local rc=g:RandomSelect(1-tp,1):GetFirst()
	-- 若随机选取的对方手卡成功表侧表示除外
	if rc and Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)>0 then
		rc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,1))
		-- 把除外的那张卡在下个回合的准备阶段回到对方手卡。若这张卡是盖放后发动且除外的卡是怪兽，4星以下时可选把对方手卡·卡组·墓地的同名卡全部除外，5星以上时可选从卡组把1只属性·种族·等级至少1项相同的5星以上怪兽加入手卡。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
		e1:SetCountLimit(1)
		e1:SetReset(RESET_PHASE+PHASE_END,2)
		e1:SetLabelObject(rc)
		-- 记录发动时的当前回合数，用于判断是否为之后的回合
		e1:SetLabel(Duel.GetTurnCount())
		e1:SetCondition(s.retcon)
		e1:SetOperation(s.retop)
		-- 为玩家tp注册在下个回合准备阶段使除外卡回到对方手卡的延迟效果
		Duel.RegisterEffect(e1,tp)
		if e:GetLabel()==1 and rc:IsType(TYPE_MONSTER) then
			if rc:IsLevelBelow(4) then
				-- 获取对方墓地中与被除外怪兽同名的可除外卡
				local gg=Duel.GetMatchingGroup(s.rmfilter,tp,0,LOCATION_GRAVE,nil,rc:GetCode())
				if gg:IsExists(Card.IsHasEffect,1,nil,EFFECT_NECRO_VALLEY) then
					return
				end
				-- 检查对方墓地存在同名卡或手卡·卡组存在潜在可除外的卡
				if (gg:GetCount()>0 or Duel.IsExistingMatchingCard(s.rmfilter2,tp,0,LOCATION_HAND+LOCATION_DECK,1,nil,rc:GetCode(),1-tp))
					-- 询问玩家tp是否适用追加效果
					and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
					-- 受王家长眠之谷限制过滤，获取对方墓地·手卡·卡组中所有与被除外怪兽同名的可除外卡
					local rg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.rmfilter),tp,0,LOCATION_GRAVE+LOCATION_HAND+LOCATION_DECK,nil,rc:GetCode(),1-tp)
					if rg:GetCount()>0 then
						-- 中断效果处理，使之后的效果视为不同时处理
						Duel.BreakEffect()
						-- 将检索到的对方手卡·卡组·墓地同名卡全部表侧表示除外
						Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
					end
				end
			elseif rc:IsLevelAbove(5)
				-- 检查自己卡组是否存在属性·种族·等级至少1项与被除外怪兽相同的5星以上怪兽
				and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,rc)
				-- 询问玩家tp是否适用从卡组检索的追加效果
				and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
				-- 中断效果处理，使之后的效果视为不同时处理
				Duel.BreakEffect()
				-- 向玩家tp发送选择要加入手卡卡片的提示
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
				-- 让玩家tp从自己卡组选择1只满足条件的高星怪兽
				local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,rc)
				if g:GetCount()>0 then
					-- 将所选怪兽以效果加入手卡
					Duel.SendtoHand(g,nil,REASON_EFFECT)
					-- 向对方玩家确认加入手卡的怪兽
					Duel.ConfirmCards(1-tp,g)
				end
			end
		end
	end
end
-- 延迟回手效果的发动条件检查：确保不在发动当回合触发，且目标卡仍带有除外标记
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 若仍处于发动的同一回合，则不触发回手效果
	if Duel.GetTurnCount()==e:GetLabel() then return false end
	if tc:GetFlagEffect(id)==0 then
		e:Reset()
		return false
	else
		return true
	end
end
-- 延迟回手效果的处理函数：将被除外的卡以效果返回对方手卡
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 将被除外的卡以效果返回对方手卡
	Duel.SendtoHand(tc,1-tp,REASON_EFFECT)
end

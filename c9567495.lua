--闘龍門
-- 效果：
-- 6星怪兽×2
-- 「斗龙门」1回合1次也能在自己场上的3阶以下的超量怪兽上面重叠来超量召唤。这张卡在超量召唤的回合不能作为超量召唤的素材。
-- ①：1回合1次，可以发动。这张卡的超量素材任意数量取除。这张卡的攻击力上升取除的超量素材种类（怪兽·魔法·陷阱）×1000，对方场上有怪兽存在的场合，那些攻击力下降所上升的数值。这个回合，这张卡可以向对方怪兽全部各作1次攻击。
local s,id,o=GetID()
-- 初始化卡片效果：注册「斗龙门」的超量召唤手续（6星怪兽×2，或1回合1次在自己场上3阶以下的超量怪兽上重叠超量召唤）、超量召唤回合不能作为超量素材的限制效果e0，以及1回合1次取除任意数量超量素材以强化自身攻击力、降低对方怪兽攻击力并获得全体攻击能力的起动效果e1
function s.initial_effect(c)
	aux.AddXyzProcedure(c,nil,6,2,s.ovfilter,aux.Stringid(id,0),2,s.xyzop)  --"是否在超量怪兽上面重叠来超量召唤？"
	c:EnableReviveLimit()
	-- 这张卡在超量召唤的回合不能作为超量召唤的素材。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
	e0:SetCondition(s.xyzcon)
	e0:SetValue(1)
	c:RegisterEffect(e0)
	-- ①：1回合1次，可以发动。这张卡的超量素材任意数量取除。这张卡的攻击力上升取除的超量素材种类（怪兽·魔法·陷阱）×1000，对方场上有怪兽存在的场合，那些攻击力下降所上升的数值。这个回合，这张卡可以向对方怪兽全部各作1次攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))  --"发动"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
end
-- 判断e0的适用条件：本卡是否处于本回合特殊召唤且召唤方式为超量召唤的状态
function s.xyzcon(e)
	local c=e:GetHandler()
	return c:IsStatus(STATUS_SPSUMMON_TURN) and c:IsSummonType(SUMMON_TYPE_XYZ)
end
-- 叠放超量召唤素材的过滤条件：表侧表示、3阶以下、超量怪兽
function s.ovfilter(c)
	return c:IsFaceup() and c:IsRankBelow(3) and c:IsType(TYPE_XYZ)
end
-- 重叠超量召唤的次数限制与誓约记录函数：检查并在本回合内禁止再次使用此方式超量召唤「斗龙门」
function s.xyzop(e,tp,chk)
	-- 发动检查（chk==0）：确认当前玩家本回合尚未记录过id对应的重叠超量召唤flag
	if chk==0 then return Duel.GetFlagEffect(tp,id)==0 end
	-- 为当前玩家注册持续至回合结束的誓约flag，用于实现「斗龙门」1回合1次的重叠超量召唤限制
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,EFFECT_FLAG_OATH,1)
end
-- 效果①的发动条件：检查自身当前未持有EFFECT_ATTACK_ALL（可以向全部怪兽各作1次攻击）的效果
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsHasEffect(EFFECT_ATTACK_ALL)
end
-- 效果①的发动检查（chk==0）：确认这张卡至少可以因效果取除1个超量素材
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_EFFECT) end
end
-- 效果①的处理函数：赋予自身本回合可向对方怪兽全部各作1次攻击的效果；若持有超量素材，则由玩家选择1张以上取除送去墓地并触发去除超量素材事件，按取除卡的种类（怪兽·魔法·陷阱）数量×1000提升自身攻击力，再在未受攻击力反转影响时让对方场上全部表侧表示怪兽的攻击力下降相同数值
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local og=c:GetOverlayGroup()
	if c:IsRelateToChain() then
		-- 这个回合，这张卡可以向对方怪兽全部各作1次攻击。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_ATTACK_ALL)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		if #og>0 then
			local ct=0
			-- 向操作玩家发送选择提示信息：请选择要取除的超量素材
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVEXYZ)  --"请选择要取除的超量素材"
			local sg=og:Select(tp,1,#og,nil)
			-- 若选中的超量素材数量大于0，则将其以效果为原因送去墓地并判断是否成功（实际取除数量>0）
			if #sg>0 and Duel.SendtoGrave(sg,REASON_EFFECT)>0 then
				-- 【真实脚本缺陷（YGO365）】因手动调用Duel.SendtoGrave取除超量素材而非引擎内置的RemoveOverlayCard，此处仅手动触发了单体事件Duel.RaiseSingleEvent(c,EVENT_DETACH_MATERIAL,...)，漏掉了ocgcore标准路径（operations.cpp:4289/4300）中配套的全局事件Duel.RaiseEvent(c,EVENT_DETACH_MATERIAL,e,0,0,0,0)。影响：监听全局去除超量素材事件的效果无法触发。正确思路：在此行后补充配套的Duel.RaiseEvent调用（或改用兼容的取除流程）
				Duel.RaiseSingleEvent(c,EVENT_DETACH_MATERIAL,e,0,0,0,0)
				for _,type in ipairs({TYPE_MONSTER,TYPE_SPELL,TYPE_TRAP}) do
					if sg:IsExists(Card.IsType,1,nil,type) then
						ct=ct+1
					end
				end
			end
			if ct>0 and c:IsFaceup() then
				-- 这张卡的攻击力上升取除的超量素材种类（怪兽·魔法·陷阱）×1000
				local e2=Effect.CreateEffect(c)
				e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e2:SetType(EFFECT_TYPE_SINGLE)
				e2:SetCode(EFFECT_UPDATE_ATTACK)
				e2:SetValue(ct*1000)
				e2:SetReset(RESET_EVENT+RESETS_STANDARD)
				c:RegisterEffect(e2)
				if not c:IsHasEffect(EFFECT_REVERSE_UPDATE) then
					-- 获取对方场上全部表侧表示的怪兽卡组
					local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
					local tc=g:GetFirst()
					while tc do
						-- 对方场上有怪兽存在的场合，那些攻击力下降所上升的数值。
						local e3=Effect.CreateEffect(c)
						e3:SetType(EFFECT_TYPE_SINGLE)
						e3:SetCode(EFFECT_UPDATE_ATTACK)
						e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
						e3:SetValue(-ct*1000)
						e3:SetReset(RESET_EVENT+RESETS_STANDARD)
						tc:RegisterEffect(e3)
						tc=g:GetNext()
					end
				end
			end
		end
	end
end

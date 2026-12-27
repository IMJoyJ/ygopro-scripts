--墓守の審神者
-- 效果：
-- 这张卡也能把3只怪兽或者1只「守墓」怪兽解放表侧表示上级召唤。
-- ①：这张卡上级召唤成功时，可以从以下效果选择最多有为这张卡的上级召唤而解放的「守墓」怪兽的数量发动。
-- ●这张卡的攻击力上升因为这张卡的上级召唤而解放的怪兽的等级合计×100。
-- ●对方场上的里侧表示怪兽全部破坏。
-- ●对方场上的全部怪兽的攻击力·守备力下降2000。
function c25524823.initial_effect(c)
	-- 这张卡也能把3只怪兽解放表侧表示上级召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(25524823,0))  --"解放3只怪兽召唤"
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	e1:SetCondition(c25524823.ttcon)
	e1:SetOperation(c25524823.ttop)
	e1:SetValue(SUMMON_TYPE_ADVANCE+SUMMON_VALUE_SELF)
	c:RegisterEffect(e1)
	-- 这张卡也能把1只「守墓」怪兽解放表侧表示上级召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(25524823,1))  --"解放1只名字带有「守墓」的怪兽召唤"
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_SUMMON_PROC)
	e2:SetCondition(c25524823.otcon)
	e2:SetOperation(c25524823.otop)
	e2:SetValue(SUMMON_TYPE_ADVANCE)
	c:RegisterEffect(e2)
	-- ①：这张卡上级召唤成功时，可以从以下效果选择最多有为这张卡的上级召唤而解放的「守墓」怪兽的数量发动。【脚本缺陷/YGO324】第28行误写为e1:SetDescription，覆盖了e1的提示文本且e3自身无描述
	local e3=Effect.CreateEffect(c)
	-- 【脚本缺陷/YGO324】严重复制粘贴变量名错误：e1已在第17行完成注册，此处应为正在配置的e3:SetDescription(aux.Stringid(25524823,6))；误写为e1会把e1（解放3只怪兽召唤）的描述文字覆盖成“效果发动”，同时导致e3缺少描述文本
	e1:SetDescription(aux.Stringid(25524823,6))  --"效果发动"
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetCondition(c25524823.condition)
	e3:SetTarget(c25524823.target)
	e3:SetOperation(c25524823.operation)
	c:RegisterEffect(e3)
	-- 素材检查效果：在上级召唤时统计被解放怪兽的等级合计与「守墓」怪兽数量，分别存入e4和e3的Label
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_MATERIAL_CHECK)
	e4:SetValue(c25524823.valcheck)
	c:RegisterEffect(e4)
	e3:SetLabelObject(e4)
	e4:SetLabelObject(e3)
end
-- 解放3只怪兽上级召唤的成立条件函数
function c25524823.ttcon(e,c,minc)
	if c==nil then return true end
	-- 判定最少祭品数不超过3且存在3只可用于上级召唤解放的怪兽
	return minc<=3 and Duel.CheckTribute(c,3)
end
-- 解放3只怪兽上级召唤的处理函数：选择并解放3只怪兽作为素材
function c25524823.ttop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 向发动玩家发送提示信息：请选择要解放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	-- 让玩家从场上选择3只祭品怪兽
	local g=Duel.SelectTribute(tp,c,3,3)
	c:SetMaterial(g)
	-- 将选中的3只怪兽以召唤及素材原因解放
	Duel.Release(g,REASON_SUMMON+REASON_MATERIAL)
end
-- 筛选函数：判定是否为「守墓」怪兽且为自己控制或对方场上表侧表示
function c25524823.otfilter(c,tp)
	return c:IsSetCard(0x2e) and (c:IsControler(tp) or c:IsFaceup())
end
-- 解放1只「守墓」怪兽上级召唤的成立条件函数
function c25524823.otcon(e,c,minc)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取双方怪兽区中所有满足otfilter条件的「守墓」怪兽
	local mg=Duel.GetMatchingGroup(c25524823.otfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,tp)
	-- 判定本卡等级在7以上、最少祭品数不超过1且可从mg中选择1只作为祭品
	return c:IsLevelAbove(7) and minc<=1 and Duel.CheckTribute(c,1,1,mg)
end
-- 解放1只「守墓」怪兽上级召唤的处理函数：选择并解放1只「守墓」怪兽作为素材
function c25524823.otop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 获取双方怪兽区中所有满足otfilter条件的「守墓」怪兽
	local mg=Duel.GetMatchingGroup(c25524823.otfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,tp)
	-- 让玩家从mg中选择1只「守墓」怪兽作为祭品
	local sg=Duel.SelectTribute(tp,c,1,1,mg)
	c:SetMaterial(sg)
	-- 将选中的1只「守墓」怪兽以召唤及素材原因解放
	Duel.Release(sg,REASON_SUMMON+REASON_MATERIAL)
end
-- 素材检查值函数：遍历本次上级召唤解放的怪兽，计算「守墓」怪兽数量存至e3的Label，计算等级合计存至e4的Label
function c25524823.valcheck(e,c)
	local g=c:GetMaterial()
	local ct=g:FilterCount(Card.IsSetCard,nil,0x2e)
	local lv=0
	local tc=g:GetFirst()
	while tc do
		lv=lv+tc:GetLevel()
		tc=g:GetNext()
	end
	e:SetLabel(lv)
	e:GetLabelObject():SetLabel(ct)
end
-- ①效果的发动条件函数：判定这张卡是否通过上级召唤方式通常召唤成功
function c25524823.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_ADVANCE)
end
-- 筛选函数：判定怪兽是否为里侧表示
function c25524823.filter(c)
	return c:IsFacedown()
end
-- ①效果的目标函数：根据解放的「守墓」怪兽数量ct，循环让玩家从三个可用效果中选择最多ct项并记录位掩码sel；若选了破盖放怪兽则设置破坏操作信息
function c25524823.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=e:GetLabel()
	local b1=e:GetLabelObject():GetLabel()>0
	-- 检测对方怪兽区是否存在里侧表示怪兽，确定第2项效果是否可选
	local b2=Duel.IsExistingMatchingCard(c25524823.filter,tp,0,LOCATION_MZONE,1,nil)
	-- 检测对方怪兽区是否存在表侧表示怪兽，确定第3项效果是否可选
	local b3=Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil)
	if chk==0 then return ct>0 and (b1 or b2 or b3) end
	local sel=0
	local off=0
	repeat
		local ops={}
		local opval={}
		off=1
		if b1 then
			ops[off]=aux.Stringid(25524823,2)  --"这张卡的攻击力上升"
			opval[off-1]=1
			off=off+1
		end
		if b2 then
			ops[off]=aux.Stringid(25524823,3)  --"对方场上盖放的怪兽全部破坏"
			opval[off-1]=2
			off=off+1
		end
		if b3 then
			ops[off]=aux.Stringid(25524823,4)  --"对方场上的全部怪兽的攻击力·守备力下降"
			opval[off-1]=3
			off=off+1
		end
		-- 弹出当前剩余可用选项让玩家选择其中一个效果
		local op=Duel.SelectOption(tp,table.unpack(ops))
		if opval[op]==1 then
			sel=sel+1
			b1=false
		elseif opval[op]==2 then
			sel=sel+2
			b2=false
		else
			sel=sel+4
			b3=false
		end
		ct=ct-1
	-- 当剩余可选次数用完、剩余可选项目不足2项或玩家选择不再继续时结束选择循环
	until ct==0 or off<3 or not Duel.SelectYesNo(tp,aux.Stringid(25524823,5))  --"是否要继续选择效果发动？"
	e:SetLabel(sel)
	if bit.band(sel,2)~=0 then
		-- 获取对方怪兽区中所有里侧表示怪兽
		local g=Duel.GetMatchingGroup(c25524823.filter,tp,0,LOCATION_MZONE,nil)
		-- 设置当前连锁的操作信息为破坏对方场上全部里侧表示怪兽
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	end
end
-- ①效果的处理函数：按目标阶段记录的位掩码sel依次执行选中的上升攻击力、破坏里侧怪兽和降低攻守效果
function c25524823.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local sel=e:GetLabel()
	if bit.band(sel,1)~=0 and c:IsFaceup() and c:IsRelateToEffect(e) then
		local lv=e:GetLabelObject():GetLabel()
		-- ●这张卡的攻击力上升因为这张卡的上级召唤而解放的怪兽的等级合计×100。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(lv*100)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
	if bit.band(sel,2)~=0 then
		-- 获取对方怪兽区中所有里侧表示怪兽
		local g=Duel.GetMatchingGroup(c25524823.filter,tp,0,LOCATION_MZONE,nil)
		if g:GetCount()>0 then
			-- 中断当前效果，使前项处理与破坏里侧怪兽视为不同时处理
			Duel.BreakEffect()
			-- 以效果原因破坏对方场上全部里侧表示怪兽
			Duel.Destroy(g,REASON_EFFECT)
		end
	end
	if bit.band(sel,4)~=0 then
		-- 获取对方怪兽区中所有表侧表示怪兽
		local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
		local tc=g:GetFirst()
		if tc then
			-- 中断当前效果，使前项处理与降攻守视为不同时处理
			Duel.BreakEffect()
			while tc do
				-- ●对方场上的全部怪兽的攻击力·守备力下降2000。（同时clone出下降守备力的e2）
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_UPDATE_ATTACK)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				e1:SetValue(-2000)
				tc:RegisterEffect(e1)
				local e2=e1:Clone()
				e2:SetCode(EFFECT_UPDATE_DEFENSE)
				tc:RegisterEffect(e2)
				tc=g:GetNext()
			end
		end
	end
end

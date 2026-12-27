--沈黙狼－カルーポ
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡召唤·特殊召唤成功的场合发动。自己卡组最上面的卡当作攻击力上升500的装备卡使用以里侧表示给这张卡装备。
-- ②：自己·对方的结束阶段发动。对方对这张卡的①的效果装备中的卡的原本种类（怪兽·魔法·陷阱）作猜测。猜中的场合，这张卡送去墓地。猜错的场合，对方手卡随机选1张丢弃，这张卡回到持有者手卡。
local s,id,o=GetID()
-- 初始化卡片效果：注册召唤成功时触发的①效果（e1）及其克隆的特殊召唤成功时触发效果（e2），以及自己·对方结束阶段必发的②效果（e3）。
function s.initial_effect(c)
	-- ①：这张卡召唤·特殊召唤成功的场合发动。自己卡组最上面的卡当作攻击力上升500的装备卡使用以里侧表示给这张卡装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_TRIGGER_F+EFFECT_TYPE_SINGLE)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(s.eqtg)
	e1:SetOperation(s.eqop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己·对方的结束阶段发动。对方对这张卡的①的效果装备中的卡的原本种类（怪兽·魔法·陷阱）作猜测。猜中的场合，这张卡送去墓地。猜错的场合，对方手卡随机选1张丢弃，这张卡回到持有者手卡。（注：e3 的 SetCategory 仅写了 CATEGORY_HANDES_OPPO，漏标了 CATEGORY_TOHAND 以及猜中分支的 CATEGORY_TOGRAVE）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_HANDES_OPPO)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id)
	e3:SetTarget(s.guesstg)
	e3:SetOperation(s.guessop)
	c:RegisterEffect(e3)
end
-- ①效果的必发目标函数（EFFECT_TYPE_TRIGGER_F）：始终返回 true。
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
-- ①效果处理：确认自身仍表侧在场、仍与效果保持联系、魔陷区有空位且卡组顶端存在可里侧放置的卡时，将其作为里侧表示装备卡装备给自身，并赋予攻击力上升500的装备效果。
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取自己卡组最上面的1张卡。
	local tc=Duel.GetDecktopGroup(tp,1):GetFirst()
	-- 检查本卡仍表侧表示、与本效果保持联系且自己魔陷区至少有1个空位。
	if c:IsFaceup() and c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查卡组顶端卡存在、处于里侧状态且玩家可以将其盖放。
		and tc and tc:IsFacedown() and Duel.IsPlayerCanSSet(tp,tc) then
		-- 禁用紧接着一次操作后的自动洗切卡组检查，以免影响卡组顺序。
		Duel.DisableShuffleCheck()
		if tc:IsForbidden() then
			-- 若卡组顶端卡属于被禁止使用的卡（IsForbidden），按规则将其送去墓地并中止后续装备处理。
			Duel.SendtoGrave(tc,REASON_RULE)
			return
		end
		-- 将卡组顶端卡以保持里侧表示的方式（up=false）装备给本卡；若装备失败则结束处理。
		if not Duel.Equip(tp,tc,c,false) then return end
		-- 创建单卡装备对象限制效果（EFFECT_EQUIP_LIMIT），限定这张装备卡只能装备给本卡自身（不会被无效）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(s.eqlimit)
		tc:RegisterEffect(e1)
		tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
		-- 当作攻击力上升500的装备卡使用（EFFECT_FLAG_SET_AVAILABLE 确保里侧状态仍生效）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_EQUIP)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
		e2:SetValue(500)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
end
-- 装备限制判定函数：仅当装备对象 c 等于该效果的拥有者（本卡）时返回 true。
function s.eqlimit(e,c)
	return e:GetOwner()==c
end
-- ②效果的必发目标函数（EFFECT_TYPE_TRIGGER_F）：始终返回 true。
function s.guesstg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
-- 筛选用于猜测的装备卡：必须是处于里侧表示且带有本卡①效果登记标记（id）的卡。
function s.eqfilter(c)
	return c:IsFacedown() and c:GetFlagEffect(id)~=0
end
-- ②效果处理：若存在①效果装备的里侧卡，让对方宣言怪兽·魔法·陷阱；猜中则将本卡送去墓地，猜错则随机丢弃对方1张手卡并将本卡回到持有者手卡。（注：第75~78行 Lua 运算符优先级中 and 高于 or，导致 and c:IsAbleToGrave() 仅绑定了 op==2 陷阱分支，虽 Duel.SendtoGrave 内部会处理不可送墓的情况、实战影响有限，但写法仍不够严谨）
function s.guessop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=c:GetEquipGroup():Filter(s.eqfilter,nil):GetFirst()
	if tc then
		-- 向对方发送选择一个卡片种类的提示信息（HINTMSG_CARDTYPE）。
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_CARDTYPE)  --"请选择一个种类"
		-- 让对方宣言1个卡片种类（0=怪兽、1=魔法、2=陷阱）。
		local op=Duel.AnnounceType(1-tp)
		if (op==0 and tc:GetOriginalType()&TYPE_MONSTER~=0)
			or (op==1 and tc:GetOriginalType()&TYPE_SPELL~=0)
			or (op==2 and tc:GetOriginalType()&TYPE_TRAP~=0)
			and c:IsAbleToGrave() then
			-- 对方猜中原本种类时，将本卡以效果送去墓地（REASON_EFFECT）。
			Duel.SendtoGrave(c,REASON_EFFECT)
		elseif (op==0 and tc:GetOriginalType()&TYPE_MONSTER==0)
			or (op==1 and tc:GetOriginalType()&TYPE_SPELL==0)
			or (op==2 and tc:GetOriginalType()&TYPE_TRAP==0) then
			-- 对方猜错原本种类时，获取对方的全部手卡组。
			local g=Duel.GetFieldGroup(1-tp,LOCATION_HAND,0)
			if g:GetCount()==0 then return end
			local sg=g:RandomSelect(1-tp,1)
			-- 随机将对方1张手卡以效果丢弃（REASON_DISCARD+REASON_EFFECT），若成功丢弃且本卡可以回手则继续执行回手。
			if Duel.SendtoGrave(sg,REASON_DISCARD+REASON_EFFECT)>0 and c:IsAbleToHand() then
				-- 将本卡回到持有者手卡。【诊断YGO402核实】第20行 e3:SetCategory(CATEGORY_HANDES_OPPO) 漏标了 CATEGORY_TOHAND（以及猜中分支对应的 CATEGORY_TOGRAVE），可能导致涉及回手/送墓分类检测的效果或 AI 漏判，建议补全 CATEGORY_TOHAND+CATEGORY_TOGRAVE。
				Duel.SendtoHand(c,nil,REASON_EFFECT)
			end
		end
	end
end

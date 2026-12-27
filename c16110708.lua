--SNo.38 タイタニック・ギャラクシー
-- 效果：
-- 光属性9星怪兽×3
-- 这张卡也能在自己场上的「No.38 希望魁龙 银河巨神」上面重叠来超量召唤。
-- ①：这张卡的攻击力上升这张卡的超量素材数量×200。
-- ②：1回合1次，以对方场上最多2张魔法·陷阱卡为对象才能发动（不能对应这个发动把作为对象的卡的效果发动）。那些卡作为这张卡的超量素材。
-- ③：把这张卡1个超量素材取除才能发动。这个回合，这张卡的原本攻击力变成1500，可以直接攻击。
local s,id,o=GetID()
-- 注册闪光No.38 银河巨神的卡名关联、超量召唤手续、苏生限制以及①（永续上升攻击力）、②（抢夺对方魔陷作为超量素材）、③（降原攻至1500并可直接攻击）三个效果
function s.initial_effect(c)
	-- 记录本卡卡文记载了「No.38 希望魁龙 银河巨神」(63767246) 的卡名
	aux.AddCodeList(c,63767246)
	aux.AddXyzProcedure(c,s.mfilter,9,3,s.ovfilter,aux.Stringid(id,0))  --"是否在「No.38 希望魁龙 银河巨神」上面重叠来超量召唤？"
	c:EnableReviveLimit()
	-- 光属性9星怪兽×3；这张卡也能在自己场上的「No.38 希望魁龙 银河巨神」上面重叠来超量召唤。①：这张卡的攻击力上升这张卡的超量素材数量×200。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))  --"攻击力上升"
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.atkval)
	c:RegisterEffect(e1)
	-- ②：1回合1次，以对方场上最多2张魔法·陷阱卡为对象才能发动（不能对应这个发动把作为对象的卡的效果发动）。那些卡作为这张卡的超量素材。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))  --"作为超量素材"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(s.target)
	e2:SetOperation(s.operation)
	c:RegisterEffect(e2)
	-- ③：把这张卡1个超量素材取除才能发动。这个回合，这张卡的原本攻击力变成1500，可以直接攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,3))  --"直接攻击"
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCost(s.datcost)
	e3:SetTarget(s.dattg)
	e3:SetOperation(s.datop)
	c:RegisterEffect(e3)
end
-- 标记该卡为「No.」38 系列怪兽
aux.xyz_number[id]=38
-- 常规超量召唤素材过滤函数：要求素材为光属性怪兽
function s.mfilter(c)
	return c:IsAttribute(ATTRIBUTE_LIGHT)
end
-- 升阶叠放召唤过滤函数：要求为表侧表示的「No.38 希望魁龙 银河巨神」(63767246)
function s.ovfilter(c)
	return c:IsFaceup() and c:IsCode(63767246)
end
-- ①效果的数值计算函数：返回这张卡当前超量素材数量乘以 200
function s.atkval(e,c)
	return c:GetOverlayCount()*200
end
-- ②效果的对象过滤函数：筛选可作为超量素材的魔法·陷阱卡（若为怪兽陷阱等怪兽卡还须可变更控制权）
function s.filter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsCanOverlay()
		and (c:IsControlerCanBeChanged() or not c:IsType(TYPE_MONSTER))
end
-- ②效果的目标函数：检查自身是超量怪兽且对方场上有可取对象的魔陷，选择1~2张设为对象并设置禁止对应发动的连锁限制（注：第55行 chkc 分支漏检 chkc:IsControler(1-tp)，且第64/68行存在导致内存泄漏的严重缺陷）
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_ONFIELD) and s.filter(chkc) and chkc~=c end
	-- 发动条件检查：自身为超量怪兽且对方场上至少有1张满足 s.filter 的魔法·陷阱卡
	if chk==0 then return c:IsType(TYPE_XYZ) and Duel.IsExistingTarget(s.filter,tp,0,LOCATION_ONFIELD,1,c) end
	-- 向发动玩家发送提示信息：请选择要作为超量素材的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
	-- 让玩家从对方场上选择1~2张满足条件的魔法·陷阱卡作为对象
	local g=Duel.SelectTarget(tp,s.filter,tp,0,LOCATION_ONFIELD,1,2,c)
	g:KeepAlive()
	-- 设置连锁限制：禁止对应②效果的发动去发动作为对象的那些卡的效果
	Duel.SetChainLimit(s.limit(g))
	-- ②效果中为配合连锁限制临时保持对象组 g 并注册清理效果的片段（以及下方辅助函数与③效果函数声明，对应「②：…（不能对应这个发动把作为对象的卡的效果发动）」）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	-- 【真缺陷/YGO101】e1:SetCode(RESET_CHAIN) 误将重置标志常量（0x80000000）当作事件代码传入（应为 EVENT_CHAIN_END=1026），导致 s.retop 永不被触发、g:KeepAlive() 的卡片组无法释放（内存泄漏）；且第68行同时写了 SetReset(RESET_CHAIN)，按 ocgcore/processor.cpp:4584,4593，reset_chain() 早于 EVENT_CHAIN_END 执行，应改为 SetCode(EVENT_CHAIN_END) 并在 s.retop 中调用 e:Reset() 替代 SetReset(RESET_CHAIN)。
	e1:SetCode(RESET_CHAIN)
	e1:SetCountLimit(1)
	e1:SetLabelObject(g)
	e1:SetOperation(s.retop)
	e1:SetReset(RESET_CHAIN)
	-- 将用于清理对象组 g 的临时连续效果注册到全局（但受第64/68行缺陷影响无法正常触发释放）
	Duel.RegisterEffect(e1,tp)
end
-- 返回连锁限制回调函数：若待连锁效果的持有卡位于对象组 g 中则返回 false 禁止发动
function s.limit(g)
	return  function (e,lp,tp)
				return not g:IsContains(e:GetHandler())
			end
end
-- 临时清理回调函数：释放此前调用 g:KeepAlive() 保留的卡片组（因第64/68行缺陷实际不会被调用）
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	e:GetLabelObject():DeleteGroup()
end
-- 过滤函数：排除免疫本效果的卡片
function s.lfilter(c,e)
	return not c:IsImmuneToEffect(e)
end
-- ②效果的处理函数：取得仍相关且不免疫本效果的对象魔陷（排除自身），先将其原本的超量素材按规则送墓，再将对象卡作为这张卡的超量素材
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取仍与当前连锁相关的对象卡，并排除自身与免疫本效果的卡
	local sg=Duel.GetTargetsRelateToChain():Filter(s.lfilter,c,e)
	if sg:GetCount()>0 and c:IsRelateToEffect(e) then
		-- 遍历待作为超量素材的每张对象卡
		for tc in aux.Next(sg) do
			local og=tc:GetOverlayGroup()
			if og:GetCount()>0 then
				-- 若对象卡自身持有超量素材，先将其超量素材按规则送去墓地
				Duel.SendtoGrave(og,REASON_RULE)
			end
		end
		-- 将筛选后的对方魔法·陷阱卡作为这张卡的超量素材叠放
		Duel.Overlay(c,sg)
	end
end
-- ③效果的目标判定函数：确认自身原本攻击力不是1500或尚无直接攻击效果（可无视能否进战阶或攻击）
function s.dattg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:GetBaseAttack()~=1500 or not c:IsHasEffect(EFFECT_DIRECT_ATTACK) end
end
-- ③效果的发动代价：检查并取除这张卡的1个超量素材
function s.datcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ③效果的处理函数：若自身仍表侧相关，则在这个回合将自身原本攻击力变为1500并赋予直接攻击能力（注：第110行 e1 缺少 RESET_DISABLE）
function s.datop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 这个回合，这张卡的原本攻击力变成1500
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_BASE_ATTACK)
		e1:SetValue(1500)
		-- 【真缺陷/YGO401】此处由发动效果赋予自身的原本攻击力变化（无 EFFECT_FLAG_SINGLE_RANGE）未在 SetReset 中包含 RESET_DISABLE（也未像下方直接攻击 e2 一样设 EFFECT_FLAG_CANNOT_DISABLE）；按官方 FAQ 18191，若缺少 RESET_DISABLE，在技能抽取/无限泡影等临时无效结束后原本攻击力可能错误回弹回 1500 而非保持失效，建议补充 +RESET_DISABLE。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		-- 可以直接攻击。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DIRECT_ATTACK)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e2)
	end
end

--FNo.0 未来龍皇ホープ
-- 效果：
-- 「No.」怪兽以外的相同阶级的超量怪兽×3
-- 规则上，这张卡的阶级当作1阶使用，这个卡名也当作「未来皇 霍普」卡使用。这张卡也能在自己场上的「未来No.0 未来皇 霍普」上面重叠来超量召唤。
-- ①：这张卡不会被战斗·效果破坏。
-- ②：1回合1次，对方把怪兽的效果发动时，把这张卡1个超量素材取除才能发动。那个发动无效。这个效果把场上的怪兽的效果的发动无效的场合，再得到那个控制权。
-- 卡片初始化函数入口；【静态误报判定 YGO259】静态分析提示未检测到「未来皇 霍普」字段(0x207f)，但在 ygopro 体系中，“规则上这个卡名也当作『未来皇 霍普』卡使用”及“阶级当作1阶使用”由卡片数据库(cards.cdb)的 setcode 与 level 字段直接赋予，无需也不应在 Lua 脚本中写 0x207f，属合法惯用法并非脚本缺陷
function c26973555.initial_effect(c)
	c:EnableReviveLimit()
	aux.AddXyzProcedureLevelFree(c,c26973555.mfilter,c26973555.xyzcheck,3,3,c26973555.ovfilter,aux.Stringid(26973555,0))  --"是否在「未来No.0 未来皇 霍普」上面重叠来超量召唤？"
	-- ①：这张卡不会被战斗·效果破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	c:RegisterEffect(e2)
	-- ②：1回合1次，对方把怪兽的效果发动时，把这张卡1个超量素材取除才能发动。那个发动无效。这个效果把场上的怪兽的效果的发动无效的场合，再得到那个控制权。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(26973555,1))
	e3:SetCategory(CATEGORY_NEGATE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c26973555.discon)
	e3:SetCost(c26973555.discost)
	e3:SetTarget(c26973555.distg)
	e3:SetOperation(c26973555.disop)
	c:RegisterEffect(e3)
end
-- 在辅助表中登记本卡的「No.」编号为 0（未来No.0）
aux.xyz_number[26973555]=0
-- 定义正规超量素材过滤函数：要求为「No.」怪兽(0x48)以外的超量怪兽
function c26973555.mfilter(c,xyzc)
	return c:IsXyzType(TYPE_XYZ) and not c:IsSetCard(0x48)
end
-- 定义正规超量素材组校验函数：要求所选3只怪兽的阶级种类数为1（即阶级全部相同）
function c26973555.xyzcheck(g)
	return g:GetClassCount(Card.GetRank)==1
end
-- 定义叠放特召替代素材过滤函数：要求为自己场上表侧表示的「未来No.0 未来皇 霍普」(65305468)
function c26973555.ovfilter(c)
	return c:IsFaceup() and c:IsCode(65305468)
end
-- 定义②效果发动条件函数：对方发动怪兽效果、本卡未被战斗破坏且该连锁的发动可以被无效
function c26973555.discon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and re:IsActiveType(TYPE_MONSTER) and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
		-- 检查当前连锁 ev 的发动能否被无效
		and Duel.IsChainNegatable(ev)
end
-- 定义②效果代价函数：检查并取除本卡1个超量素材作为发动代价
function c26973555.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 定义②效果目标函数：声明效果发动无效的操作信息；若对方怪兽效果在怪兽区发动且与该效果有关联、未被战破，则同时声明夺取控制权分类与操作信息
function c26973555.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	e:SetCategory(CATEGORY_NEGATE)
	-- 设置操作信息：声明本次连锁处理将使对方怪兽效果的发动无效
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	-- 判断对方怪兽效果是否从怪兽区域发动且触发卡仍与该效果有关联
	if Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)==LOCATION_MZONE and re:GetHandler():IsRelateToEffect(re)
		and not re:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) then
		e:SetCategory(CATEGORY_NEGATE+CATEGORY_CONTROL)
		-- 设置操作信息：声明本次连锁处理将夺取对方怪兽的控制权
		Duel.SetOperationInfo(0,CATEGORY_CONTROL,eg,1,0,0)
	end
end
-- 定义②效果处理函数：无效对方的发动，若该发动来源为怪兽区且仍有关联且未被战破，则中断效果并得到其控制权
function c26973555.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁 ev 的发动无效，若成功且对方怪兽满足从怪兽区发动的条件则继续处理
	if Duel.NegateActivation(ev) and Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)==LOCATION_MZONE
		and re:GetHandler():IsRelateToEffect(re) and not re:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) then
		-- 中断效果处理，使之后的夺取控制权与前面的无效发动视为不同时处理
		Duel.BreakEffect()
		-- 得到该对方怪兽的控制权
		Duel.GetControl(re:GetHandler(),tp)
	end
end

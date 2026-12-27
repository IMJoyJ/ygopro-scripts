--優麗なる霊鏡姫
-- 效果：
-- 有怪兽卡装备的怪兽＋恶魔族怪兽卡
-- 把自己的手卡·场上的上记的卡送去墓地的场合才能特殊召唤。这个卡名的②的效果1回合只能使用1次。
-- ①：「优丽的灵镜姬」在自己场上只能有1张表侧表示存在。
-- ②：怪兽为让卡的效果发动而从手卡送去墓地的场合，可以从以下效果选择1个发动。
-- ●那之内的1只当作攻击力上升500的装备魔法卡使用给这张卡装备。
-- ●自己抽1张。
local s,id,o=GetID()
-- 注册卡片初始化效果：设置场上同名卡唯一性、苏生限制、融合素材与接触融合手续、特殊召唤条件限制以及②的诱发选发效果
function s.initial_effect(c)
	c:SetUniqueOnField(1,0,id)
	c:EnableReviveLimit()
	-- 为这张卡添加融合召唤素材要求：满足ffilter1（装备有怪兽卡的怪兽）的1只卡和满足ffilter2（恶魔族怪兽卡）的1只卡
	aux.AddFusionProcFunFun(c,s.ffilter1,s.ffilter2,1,true)
	-- 注册接触融合手续：把自己的手卡·场上的上记融合素材送去墓地作为代价即可特殊召唤，无需使用「融合」魔法
	aux.AddContactFusionProcedure(c,Card.IsAbleToGraveAsCost,LOCATION_ONFIELD+LOCATION_HAND,0,Duel.SendtoGrave,REASON_COST)
	-- 把自己的手卡·场上的上记的卡送去墓地的场合才能特殊召唤。（且因EnableReviveLimit和空的EFFECT_SPSUMMON_CONDITION限制，不能用其他方式融合召唤或一般特殊召唤）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	c:RegisterEffect(e1)
	-- ②：怪兽为让卡的效果发动而从手卡送去墓地的场合，可以从以下效果选择1个发动。（这个卡名的②的效果1回合只能使用1次。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"发动效果"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.tscon)
	e2:SetTarget(s.tstg)
	e2:SetOperation(s.tsop)
	c:RegisterEffect(e2)
end
-- 辅助过滤条件：原本卡种类为怪兽卡（用于判断装备卡是否为怪兽卡）
function s.eqilter(c)
	return c:GetOriginalType()&TYPE_MONSTER~=0
end
-- 融合素材1条件：该卡的装备卡组中存在至少1张原本种类为怪兽卡的卡
function s.ffilter1(c,fc,sub,mg,sg)
	return c:GetEquipGroup():IsExists(s.eqilter,1,nil)
end
-- 融合素材2条件：原本种类为怪兽卡且种族为恶魔族的卡
function s.ffilter2(c,fc,sub,mg,sg)
	return c:GetOriginalType()&TYPE_MONSTER~=0 and c:IsRace(RACE_FIEND)
end
-- 触发过滤条件：此前位于手卡且当前为怪兽的卡
function s.tgfilter(c)
	return c:IsPreviousLocation(LOCATION_HAND) and c:IsType(TYPE_MONSTER)
end
-- 效果②的发动条件：必须在某个已发动的效果（re:IsActivated()）作为代价（REASON_COST）将手卡怪兽送去墓地时才能发动
function s.tscon(e,tp,eg,ep,ev,re,r,rp)
	if not re then return false end
	local rc=re:GetHandler()
	return r&REASON_COST~=0 and eg:IsExists(s.tgfilter,1,nil) and re:IsActivated()
end
-- 装备候选过滤条件：此前位于手卡的怪兽且未被「禁止令」等禁止使用（not c:IsForbidden()）
function s.eqfilter(c)
	return c:IsPreviousLocation(LOCATION_HAND) and c:IsType(TYPE_MONSTER) and not c:IsForbidden()
end
-- 效果②的目标选择与分支处理函数：分别检查装备(b1)与抽卡(b2)两个选项是否满足条件，让控制者选择其一并设置相应的分类与操作信息（注：第68行操作信息存在缺陷，见对应注释）
function s.tstg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查分支1（装备）是否可行：本次送去墓地的卡群eg中存在可装备怪兽且自己魔法与陷阱区域仍有空位
	local b1=eg:IsExists(s.eqfilter,1,nil) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
	-- 检查分支2（抽卡）是否可行：自己当前可以因效果抽1张卡
	local b2=Duel.IsPlayerCanDraw(tp,1)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 and b2 then
		-- 两个选项均可行时，让控制者选择「装备」或「抽卡」
		op=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))  --"装备/抽卡"
	elseif b1 then
		-- 仅装备选项可行时，让控制者确认选择「装备」选项
		op=Duel.SelectOption(tp,aux.Stringid(id,1))  --"装备"
	else
		-- 仅抽卡选项可行时，让控制者确认选择「抽卡」选项（返回值+1以对应op==1分支）
		op=Duel.SelectOption(tp,aux.Stringid(id,2))+1  --"抽卡"
	end
	e:SetLabel(op)
	if op==0 then
		e:SetCategory(0)
		-- 【脚本缺陷 YGO384】Duel.SetOperationInfo第6参数误写为0而非LOCATION_GRAVE（且targets为nil、target_player为0）：王家长眠之谷c47355498的discheck严格校验v==LOCATION_GRAVE and ct>0，否则仅在tg非空时遍历校验，导致此声明完全无效、属于死代码，无法在连锁处理前被王谷等效果正确识别为涉及墓地的效果；应将第6参改为LOCATION_GRAVE（并视意图设置target_player与targets）
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,0,0)
	else
		e:SetCategory(CATEGORY_DRAW)
		-- 声明当前连锁的操作信息：控制者自己抽1张卡
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
	end
end
-- 效果②的处理函数：根据e:GetLabel()记录的选项，分别执行从eg中选1只怪兽作为攻击力上升500的装备魔法卡装备给自身，或自己抽1张卡
function s.tsop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if e:GetLabel()==0 then
		-- 确认自身仍表侧表示并与本效果关联，且自己魔法与陷阱区域有空位
		if c:IsFaceup() and c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
			-- 提示控制者选择要装备的怪兽卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
			-- 从本次送去墓地的卡群eg中按受王家长眠之谷影响的过滤条件选择1只怪兽作为装备卡
			local ec=eg:FilterSelect(tp,aux.NecroValleyFilter(s.eqfilter),1,1,nil):GetFirst()
			-- 若未选出有效怪兽或装备操作失败则中止后续处理
			if ec==nil or not Duel.Equip(tp,ec,c) then return end
			-- 那之内的1只当作攻击力上升500的装备魔法卡使用给这张卡装备。（绑定装备对象仅限这张卡自身）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetLabelObject(c)
			e1:SetValue(s.eqlimit)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			ec:RegisterEffect(e1)
			-- 当作攻击力上升500的装备魔法卡使用给这张卡装备。（授予装备怪兽攻击力上升500的效果）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_EQUIP)
			e2:SetCode(EFFECT_UPDATE_ATTACK)
			e2:SetValue(500)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			ec:RegisterEffect(e2)
		end
	else
		-- 自己抽1张。
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
-- 装备限制判断函数：仅允许装备给e:GetLabelObject()记录的「优丽的灵镜姬」自身
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end

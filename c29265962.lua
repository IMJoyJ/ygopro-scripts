--同姓同名同盟罷業
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以自己场上1只表侧表示怪兽为对象才能发动。原本卡名和那只自己怪兽相同的2只怪兽从自己的手卡·卡组·墓地当作装备魔法卡使用给作为对象的怪兽装备。那只怪兽只要这个效果把怪兽2只都装备中，不能攻击，不会被战斗破坏。这张卡的发动后，直到回合结束时自己不是原本种族和作为对象的怪兽相同的怪兽不能特殊召唤。
local s,id,o=GetID()
-- 初始化卡片脚本，注册这个卡名的卡1回合只能发动1张的通常魔法发动效果e1
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：以自己场上1只表侧表示怪兽为对象才能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 定义对象过滤条件：检查自己场上表侧表示怪兽的原本卡名，并确认手卡·卡组·墓地中至少有2只同名怪兽符合s.eqfilter可被装备
function s.filter(c,tp)
	local code=c:GetOriginalCodeRule()
	-- 确认怪兽表侧表示且手卡·卡组·墓地存在至少2只符合s.eqfilter的同名怪兽
	return c:IsFaceup() and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_HAND,0,2,nil,code,tp)
end
-- 定义装备怪兽过滤条件：规则上原本卡名与目标相同、为怪兽卡、满足场上唯一性检查且未被禁止
function s.eqfilter(c,code,tp)
	return c:IsOriginalCodeRule(code) and c:IsType(TYPE_MONSTER) and c:CheckUniqueOnField(tp) and not c:IsForbidden()
end
-- 定义发动检查与对象校验：考虑本卡若从手卡发动将占用1个魔陷区空位，确保扣除后至少还有2个空位并存在合法目标
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.filter(chkc,tp) end
	local b=e:IsHasType(EFFECT_TYPE_ACTIVATE) and not e:GetHandler():IsLocation(LOCATION_SZONE)
	-- 获取自己魔陷区当前的可用空位数量
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if b then ft=ft-1 end
	if chk==0 then return ft>1
		-- 检查自己怪兽区是否存在至少1只满足s.filter的可取对象怪兽
		and Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 向自己发送选择要装备对象的卡片提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从自己怪兽区选择1只满足s.filter的表侧表示怪兽作为效果对象
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil,tp)
end
-- 定义效果处理逻辑：检查对象与魔陷区空位并从手卡·卡组·墓地选择2只同名怪兽当作装备魔法卡装备给对象，同时赋予双装备存在期间不能攻击且不会被战斗破坏的效果（注：第44行批量Equip未启用分步模式，见id=17说明）
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时作为对象的自己场上怪兽
	local tc=Duel.GetFirstTarget()
	local code=tc:GetOriginalCodeRule()
	-- 处理时确认对象仍与效果关联、表侧表示、为怪兽且自己魔陷区至少有2个空位
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsType(TYPE_MONSTER) and Duel.GetLocationCount(tp,LOCATION_SZONE)>1
		-- 同时确认手卡·卡组·墓地中受王谷过滤后仍存在至少2只符合s.eqfilter的怪兽
		and Duel.GetMatchingGroupCount(aux.NecroValleyFilter(s.eqfilter),tp,LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE,0,nil,code,tp)>1 then
		-- 向自己发送选择要装备的卡片的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 让玩家从手卡·卡组·墓地选择正好2只符合条件的同名怪兽
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.eqfilter),tp,LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE,0,2,2,nil,code,tp)
		if #g<2 then return end
		g:KeepAlive()
		local ec=g:GetFirst()
		while ec do
			-- 【脚本缺陷 YGO376】在 while ec do 循环中批量调用 Duel.Equip(tp,ec,tc) 时未启用分步模式（第5参数 is_step=true）并在循环后调用 Duel.EquipComplete()。核实 ocgcore（libduel.cpp 第1346-1388行），默认 is_step=false 会让每次循环都单独立即启用装备效果、执行 adjust_instant 并各自触发一次 EVENT_EQUIP，破坏“同时装备2只怪兽”的原子性，可能导致依赖装备事件的效果被触发两次或在仅装备1只时提前介入。正确写法：改为 Duel.Equip(tp,ec,tc,true,true) 并在 while 循环结束后调用 Duel.EquipComplete()。
			if Duel.Equip(tp,ec,tc) then
				ec:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,0,id)
				-- 当作装备魔法卡使用给作为对象的怪兽装备。
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_EQUIP_LIMIT)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetLabelObject(tc)
				e1:SetValue(s.eqlimit)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				ec:RegisterEffect(e1)
			end
			ec=g:GetNext()
		end
		-- 那只怪兽只要这个效果把怪兽2只都装备中，不能攻击，
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_ATTACK)
		e1:SetLabelObject(g)
		e1:SetCondition(s.chkcon)
		tc:RegisterEffect(e1)
		-- 不会被战斗破坏。
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e2:SetValue(1)
		e2:SetLabelObject(g)
		e2:SetCondition(s.chkcon)
		tc:RegisterEffect(e2)
	end
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 这张卡的发动后，直到回合结束时自己不是原本种族和作为对象的怪兽相同的怪兽不能特殊召唤。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetTargetRange(1,0)
		e1:SetLabel(tc:GetOriginalRace())
		e1:SetTarget(s.splimit)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 向玩家tp注册直到回合结束时的特召种族限制效果
		Duel.RegisterEffect(e1,tp)
	end
end
-- 定义特召限制过滤函数：禁止特殊召唤原本种族与对象怪兽不同的怪兽
function s.splimit(e,c)
	return c:GetOriginalRace()&e:GetLabel()==0
end
-- 定义装备状态检查过滤函数：确认卡片仍带有本次发动登记的flag且在目标怪兽的装备组中
function s.chkfilter(c,id,eg)
	return c:GetFlagEffect(id)>0 and eg:IsContains(c)
end
-- 定义不能攻击与战破免疫的适用条件：确认由本效果装备且仍留在对象身上的怪兽数量恰好为2只
function s.chkcon(e)
	local eg=e:GetHandler():GetEquipGroup()
	local g=e:GetLabelObject()
	return g:Filter(s.chkfilter,nil,id,eg):GetCount()==2
end
-- 定义装备对象限制函数：只允许装备给发动时记录的目标怪兽tc
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end

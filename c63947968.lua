--ミレニアム・アブソリューター
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡在手卡存在的场合才能发动。这张卡当作永续魔法卡使用在自己的魔法与陷阱区域表侧表示放置。
-- ②：这张卡是当作永续魔法卡使用的状态，对方的效果发动的场合才能发动。这张卡特殊召唤。那之后，可以让自己基本分回复场上1只怪兽的攻击力一半的数值。
-- ③：这张卡和怪兽进行战斗的场合，那2只不会被那次战斗破坏。
local s,id,o=GetID()
-- 初始化卡片效果：注册①（手卡当作永续魔法卡放置）、②（永续魔法状态对方发动效果时自身特招并可选回复LP）、③（战斗双方不被战破）三个效果
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡在手卡存在的场合才能发动。这张卡当作永续魔法卡使用在自己的魔法与陷阱区域表侧表示放置。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"当作魔法卡放置"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：这张卡是当作永续魔法卡使用的状态，对方的效果发动的场合才能发动。这张卡特殊召唤。那之后，可以让自己基本分回复场上1只怪兽的攻击力一半的数值。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_SZONE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- ③：这张卡和怪兽进行战斗的场合，那2只不会被那次战斗破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e3:SetTarget(s.indtg)
	e3:SetValue(1)
	c:RegisterEffect(e3)
end
-- 效果①的发动检查函数（Target）：确认自己魔陷区有空位
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己魔法与陷阱区域是否存在至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
end
-- 效果①的处理函数：将这张卡移动到自己魔陷区并赋予其当作永续魔法卡使用的单卡类型变更效果
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡从手卡表侧表示放置到自己魔法与陷阱区域并启用其效果
	if Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
		-- 这张卡当作永续魔法卡使用在自己的魔法与陷阱区域表侧表示放置。
		local e1=Effect.CreateEffect(c)
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		c:RegisterEffect(e1)
	end
end
-- 效果②的发动条件函数：检查当前是否为当作永续魔法卡使用的状态，且发动效果的玩家不是自己（注：rp~=tp 对 EVENT_CHAINING 属规范建议，详见第55行诊断）
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- [YGO104 核查：低风险风格建议/误报] 经查 ocgcore/processor.cpp:4286，EVENT_CHAINING 触发时传入的 rp 为 clit.triggering_player（必为0或1，不会为 PLAYER_NONE），故此处 rp~=tp 不会因 PLAYER_NONE 误触发；但按规范仍建议写作 rp==1-tp 更严谨清晰。
	return e:GetHandler():GetType()==TYPE_SPELL+TYPE_CONTINUOUS and rp~=tp
end
-- 效果②的发动检查与操作信息设置：确认怪兽区有空位、自己能特招该参数的怪兽，并登记特殊召唤自身的操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域有空位且玩家可以特殊召唤本卡（卡组字段0x1ae、效果怪兽、1300/1400、4星、幻想魔族、风属性）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,id,0x1ae,TYPE_MONSTER+TYPE_EFFECT,1300,1400,4,RACE_ILLUSION,ATTRIBUTE_WIND) end
	-- 登记当前连锁将要把这张卡特殊召唤的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 过滤函数：筛选表侧表示且攻击力不为0的怪兽（用于可选回复基本分）
function s.filter(c)
	return not c:IsAttack(0) and c:IsFaceup()
end
-- 效果②的处理函数：特招自身后，若场上有攻击力不为0的表侧表示怪兽且玩家选择适用，则选1只并回复其攻击力一半的LP
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若自身仍与效果相关联且成功特殊召唤到自己场上，场上存在符合条件的怪兽，并且玩家选择“是”则继续执行回复LP
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否回复基本分？"
		-- 向自己发送提示：请选择表侧表示的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
		-- 从双方场上选择1只表侧表示且攻击力不为0的怪兽（不取对象）
		local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
		-- 对选中的怪兽播放被选择动画提示
		Duel.HintSelection(g)
		local tc=g:GetFirst()
		-- 中断效果处理，使特招与后续回复LP视为不同时处理
		Duel.BreakEffect()
		-- [YGO402 真实缺陷] 让控制者回复所选怪兽攻击力一半的LP；虽然回复为可选处理，但效果② e2:SetCategory(CATEGORY_SPECIAL_SUMMON) 漏掉了 CATEGORY_RECOVER，会导致依赖类别判定（如 IsHasCategory(CATEGORY_RECOVER)）的卡片与 AI 无法识别其包含回复LP效果，应改为 SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_RECOVER)。另经查 ocgcore/libduel.cpp:1326，Duel.Recover 以 (int32_t)lua_tonumber 读取参数，奇数攻击力除以2会被正常截断为整数，不会报错或归零。
		Duel.Recover(tp,tc:GetAttack()/2,REASON_EFFECT)
	end
end
-- 效果③的适用范围判定函数：判断怪兽是否为自身或正在与自身进行战斗的怪兽
function s.indtg(e,c)
	local tc=e:GetHandler()
	return c==tc or c==tc:GetBattleTarget()
end
